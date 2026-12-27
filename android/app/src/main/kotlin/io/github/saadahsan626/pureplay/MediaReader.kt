package io.github.saadahsan626.pureplay

import android.content.ContentUris
import android.content.Context
import android.database.Cursor
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.util.Size
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException

/** Reads songs and videos from Android's own media index. It never changes a file. */
class MediaReader(context: Context) {
    private val resolver = context.contentResolver

    fun songs(): List<Map<String, Any?>> {
        val columns = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.ALBUM_ID,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.DATE_ADDED,
            MediaStore.Audio.Media.DATA,
        )
        return query(SONGS, columns, "${MediaStore.Audio.Media.IS_MUSIC} != 0") { row ->
            val path = row.text(MediaStore.Audio.Media.DATA).orEmpty()
            if (VOICE_FOLDERS.any { path.contains(it, ignoreCase = true) }) {
                null
            } else {
                mapOf(
                    "id" to row.number(MediaStore.Audio.Media._ID),
                    "title" to row.text(MediaStore.Audio.Media.TITLE),
                    "artist" to row.tag(MediaStore.Audio.Media.ARTIST),
                    "album" to row.tag(MediaStore.Audio.Media.ALBUM),
                    "albumId" to row.number(MediaStore.Audio.Media.ALBUM_ID),
                    "durationMs" to row.number(MediaStore.Audio.Media.DURATION),
                    "addedAtSeconds" to row.number(MediaStore.Audio.Media.DATE_ADDED),
                    "folder" to folderOf(path),
                )
            }
        }
    }

    fun videos(): List<Map<String, Any?>> {
        val columns = arrayOf(
            MediaStore.Video.Media._ID,
            MediaStore.Video.Media.DISPLAY_NAME,
            MediaStore.Video.Media.DURATION,
            MediaStore.Video.Media.SIZE,
            MediaStore.Video.Media.DATE_ADDED,
            MediaStore.Video.Media.DATA,
        )
        return query(VIDEOS, columns, null) { row ->
            mapOf(
                "id" to row.number(MediaStore.Video.Media._ID),
                "name" to row.text(MediaStore.Video.Media.DISPLAY_NAME),
                "durationMs" to row.number(MediaStore.Video.Media.DURATION),
                "sizeBytes" to row.number(MediaStore.Video.Media.SIZE),
                "addedAtSeconds" to row.number(MediaStore.Video.Media.DATE_ADDED),
                "folder" to folderOf(row.text(MediaStore.Video.Media.DATA).orEmpty()),
            )
        }
    }

    /** JPEG bytes, or null when the song has no artwork. */
    fun songArtwork(id: Long, albumId: Long, size: Int): ByteArray? = imageOrNull {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            resolver.loadThumbnail(ContentUris.withAppendedId(SONGS, id), Size(size, size), null)
        } else {
            albumArt(ContentUris.withAppendedId(ALBUM_ART, albumId), size)
        }
    }

    /** JPEG bytes, or null when no frame can be read. */
    fun videoThumbnail(id: Long, size: Int): ByteArray? = imageOrNull {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            resolver.loadThumbnail(ContentUris.withAppendedId(VIDEOS, id), Size(size, size), null)
        } else {
            @Suppress("DEPRECATION")
            MediaStore.Video.Thumbnails.getThumbnail(
                resolver,
                id,
                MediaStore.Video.Thumbnails.MINI_KIND,
                null,
            )
        }
    }

    private fun albumArt(uri: Uri, size: Int): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
        var sample = 1
        while (minOf(bounds.outWidth, bounds.outHeight) / (sample * 2) >= size) sample *= 2
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        return resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) }
    }

    private fun imageOrNull(load: () -> Bitmap?): ByteArray? {
        // Android reports missing artwork as an IOException.
        val bitmap = try {
            load()
        } catch (_: IOException) {
            null
        } ?: return null
        return ByteArrayOutputStream().use { out ->
            bitmap.compress(Bitmap.CompressFormat.JPEG, 85, out)
            bitmap.recycle()
            out.toByteArray()
        }
    }

    private fun query(
        uri: Uri,
        columns: Array<String>,
        where: String?,
        read: (Cursor) -> Map<String, Any?>?,
    ): List<Map<String, Any?>> {
        val newestFirst = "${MediaStore.MediaColumns.DATE_ADDED} DESC"
        val cursor = resolver.query(uri, columns, where, null, newestFirst)
            ?: throw IllegalStateException("The media index is not available")
        return cursor.use {
            buildList { while (it.moveToNext()) read(it)?.let(::add) }
        }
    }

    private fun folderOf(path: String): String = File(path).parentFile?.name.orEmpty()

    private fun Cursor.text(column: String): String? = getString(getColumnIndexOrThrow(column))

    private fun Cursor.number(column: String): Long = getLong(getColumnIndexOrThrow(column))

    private fun Cursor.tag(column: String): String? =
        text(column)?.takeUnless { it.isBlank() || it == MediaStore.UNKNOWN_STRING }

    private companion object {
        val SONGS: Uri = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        val VIDEOS: Uri = MediaStore.Video.Media.EXTERNAL_CONTENT_URI
        val ALBUM_ART: Uri = Uri.parse("content://media/external/audio/albumart")

        /** Android marks these recordings as music, but they are not songs. */
        val VOICE_FOLDERS = listOf(
            "/WhatsApp Voice Notes/",
            "/WhatsApp Business Voice Notes/",
            "/Recordings/",
            "/Voice Recorder/",
            "/Sound_recorder/",
            "/Call Recordings/",
            "/CallRecord/",
        )
    }
}
