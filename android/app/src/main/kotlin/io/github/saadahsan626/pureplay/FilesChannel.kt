package io.github.saadahsan626.pureplay

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentUris
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import android.provider.MediaStore
import android.provider.OpenableColumns
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.charset.CharacterCodingException
import java.nio.charset.Charset
import java.util.concurrent.Executors

/**
 * Subtitle and lyrics files. Android doesn't let an app look for files like these by itself, so
 * the user picks a file, or a folder that PurePlay may read from then on.
 */
class FilesChannel :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener {
    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private val mainThread = Handler(Looper.getMainLooper())
    private val files = Executors.newSingleThreadExecutor()
    private var binding: ActivityPluginBinding? = null
    private var picking: MethodChannel.Result? = null

    /** Lyrics files by their name in small letters. Null until the folder was read. */
    private var lyrics: Map<String, Uri>? = null

    private val resolver get() = context.contentResolver
    private val saved get() = context.getSharedPreferences("files", Context.MODE_PRIVATE)
    private val lyricsFolder get() = saved.getString(LYRICS_FOLDER, null)?.let(Uri::parse)

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "pureplay/files")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        files.shutdownNow()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            // Phones disagree about the type of these files, so Dart checks the name afterwards.
            "pickText" -> pick(
                result,
                PICK_TEXT,
                Intent(Intent.ACTION_OPEN_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE)
                    .setType("*/*"),
            )
            "pickLyricsFolder" -> pick(
                result,
                PICK_FOLDER,
                Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
                    .addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION),
            )
            "getLyricsFolder" -> result.success(lyricsFolder?.let(::folderName))
            "findLyrics" -> {
                val id = call.argument<Number>("songId")!!.toLong()
                val title = call.argument<String>("title")!!
                run(result) { findLyrics(id, title) }
            }
            else -> result.notImplemented()
        }
    }

    private fun run(result: MethodChannel.Result, work: () -> Any?) {
        files.execute {
            try {
                val value = work()
                mainThread.post { result.success(value) }
            } catch (e: Exception) {
                mainThread.post { result.error("files", e.message, null) }
            }
        }
    }

    private fun pick(result: MethodChannel.Result, code: Int, intent: Intent) {
        val activity = binding?.activity
        if (activity == null || picking != null) {
            result.success(null)
            return
        }
        picking = result
        try {
            activity.startActivityForResult(intent, code)
        } catch (e: ActivityNotFoundException) {
            picking = null
            result.error("files", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PICK_TEXT && requestCode != PICK_FOLDER) return false
        val result = picking ?: return true
        picking = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
        } else if (requestCode == PICK_TEXT) {
            run(result) { mapOf("name" to nameOf(uri), "text" to textOf(uri)) }
        } else {
            run(result) { useLyricsFolder(uri) }
        }
        return true
    }

    private fun useLyricsFolder(folder: Uri): String {
        resolver.takePersistableUriPermission(folder, Intent.FLAG_GRANT_READ_URI_PERMISSION)
        lyricsFolder?.takeIf { it != folder }?.let {
            try {
                resolver.releasePersistableUriPermission(it, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            } catch (_: SecurityException) {
                // The user already took it back.
            }
        }
        saved.edit().putString(LYRICS_FOLDER, folder.toString()).apply()
        lyrics = null
        return folderName(folder)
    }

    /** "primary:Music/Lyrics" becomes "Lyrics". */
    private fun folderName(folder: Uri): String =
        DocumentsContract.getTreeDocumentId(folder).substringAfterLast('/').substringAfterLast(':')

    /** The text of the lyrics file named like the song's file or title, or null. */
    private fun findLyrics(songId: Long, title: String): String? {
        val folder = lyricsFolder ?: return null
        val names = listOfNotNull(fileNameOf(songId)?.substringBeforeLast('.'), title)
        val known = lyrics ?: try {
            readFolder(folder).also { lyrics = it }
        } catch (_: SecurityException) {
            // The user took the access back, or the folder is gone.
            saved.edit().remove(LYRICS_FOLDER).apply()
            return null
        }
        val file = names.firstNotNullOfOrNull { known[it.trim().lowercase()] } ?: return null
        return textOf(file)
    }

    private fun fileNameOf(songId: Long): String? = resolver.query(
        ContentUris.withAppendedId(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, songId),
        arrayOf(MediaStore.MediaColumns.DISPLAY_NAME),
        null,
        null,
        null,
    )?.use { if (it.moveToFirst()) it.getString(0) else null }

    /** Also looks in the folders inside it, within reason. */
    private fun readFolder(tree: Uri): Map<String, Uri> {
        val found = HashMap<String, Uri>()
        val waiting = ArrayDeque(listOf(DocumentsContract.getTreeDocumentId(tree)))
        var foldersRead = 0
        while (waiting.isNotEmpty() && foldersRead++ < MAX_FOLDERS) {
            val children =
                DocumentsContract.buildChildDocumentsUriUsingTree(tree, waiting.removeFirst())
            val columns = arrayOf(
                Document.COLUMN_DOCUMENT_ID,
                Document.COLUMN_DISPLAY_NAME,
                Document.COLUMN_MIME_TYPE,
            )
            resolver.query(children, columns, null, null, null)?.use {
                while (it.moveToNext()) {
                    val id = it.getString(0)
                    val name = it.getString(1).orEmpty()
                    if (it.getString(2) == Document.MIME_TYPE_DIR) {
                        waiting.add(id)
                    } else if (name.endsWith(".lrc", ignoreCase = true)) {
                        found.putIfAbsent(
                            name.dropLast(4).trim().lowercase(),
                            DocumentsContract.buildDocumentUriUsingTree(tree, id),
                        )
                    }
                }
            }
        }
        return found
    }

    private fun nameOf(uri: Uri): String =
        resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
            .orEmpty()

    /** Empty for a file that is far too large, such as a video picked by mistake. */
    private fun textOf(uri: Uri): String {
        val bytes = resolver.openInputStream(uri)?.use { input ->
            val out = ByteArrayOutputStream()
            val part = ByteArray(8192)
            while (true) {
                val count = input.read(part)
                if (count < 0) break
                out.write(part, 0, count)
                if (out.size() > MAX_TEXT_BYTES) return ""
            }
            out.toByteArray()
        } ?: throw IOException("The file could not be opened")
        return decode(bytes)
    }

    /** These files don't say how their letters are stored. Most are UTF-8. */
    private fun decode(bytes: ByteArray): String {
        fun startsWith(vararg mark: Int) =
            bytes.size >= mark.size && mark.indices.all { bytes[it] == mark[it].toByte() }
        return when {
            startsWith(0xFF, 0xFE) || startsWith(0xFE, 0xFF) -> String(bytes, Charsets.UTF_16)
            startsWith(0xEF, 0xBB, 0xBF) -> String(bytes, 3, bytes.size - 3, Charsets.UTF_8)
            else -> try {
                Charsets.UTF_8.newDecoder().decode(ByteBuffer.wrap(bytes)).toString()
            } catch (_: CharacterCodingException) {
                String(bytes, Charset.forName("windows-1252"))
            }
        }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addActivityResultListener(this)
        // A lyrics file may have been added while PurePlay was closed.
        files.execute { lyrics = null }
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onDetachedFromActivity() {
        binding?.removeActivityResultListener(this)
        binding = null
        picking?.success(null)
        picking = null
    }

    private companion object {
        const val PICK_TEXT = 4207
        const val PICK_FOLDER = 4208
        const val LYRICS_FOLDER = "lyrics_folder"
        const val MAX_FOLDERS = 500
        const val MAX_TEXT_BYTES = 5 * 1024 * 1024
    }
}
