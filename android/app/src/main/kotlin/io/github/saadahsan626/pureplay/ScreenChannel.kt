package io.github.saadahsan626.pureplay

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.media.session.MediaController
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.charset.CharacterCodingException
import java.nio.charset.Charset
import java.util.concurrent.Executors
import kotlin.math.roundToInt

/** Brightness, volume, headphone buttons and Android's file picker, for the video player. */
class ScreenChannel :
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
    private var session: MediaSession? = null
    private var musicController: MediaController? = null

    private val audio get() = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "pureplay/screen")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        files.shutdownNow()
        releaseButtons()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "takeButtons" -> {
                takeButtons(isPlaying = call.arguments as Boolean)
                return result.success(null)
            }
            "releaseButtons" -> {
                releaseButtons()
                return result.success(null)
            }
        }
        val activity = binding?.activity
        if (activity == null) {
            result.error("screen", "The app is not open", null)
            return
        }
        when (call.method) {
            "getBrightness" -> result.success(brightness(activity))
            "setBrightness" -> {
                // At 0 some phones turn the screen fully black.
                setBrightness(activity, (call.arguments as Double).toFloat().coerceAtLeast(0.02f))
                result.success(null)
            }
            // Gives the screen back to the phone's own setting.
            "resetBrightness" -> {
                setBrightness(activity, WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE)
                result.success(null)
            }
            "getVolume" -> result.success(
                audio.getStreamVolume(AudioManager.STREAM_MUSIC).toDouble() / maxVolume(),
            )
            "setVolume" -> try {
                val step = (call.arguments as Double * maxVolume()).roundToInt()
                audio.setStreamVolume(AudioManager.STREAM_MUSIC, step, 0)
                result.success(null)
            } catch (e: SecurityException) {
                result.error("screen", e.message, null)
            }
            "pickSubtitle" -> pickSubtitle(activity, result)
            else -> result.notImplemented()
        }
    }

    /** Without its own session, a headphone button would start the music instead. */
    private fun takeButtons(isPlaying: Boolean) {
        val current = session ?: MediaSession(context, "PurePlay video").also {
            it.setCallback(
                object : MediaSession.Callback() {
                    // Never plays a video that can't be seen.
                    override fun onPlay() {
                        if (binding?.activity?.hasWindowFocus() == true) {
                            channel.invokeMethod("play", null)
                        }
                    }

                    override fun onPause() = channel.invokeMethod("pause", null)
                },
                mainThread,
            )
            session = it
            // Buttons pressed while PurePlay is open go to the window's controller,
            // which is the music's until now.
            binding?.activity?.let { activity ->
                musicController = activity.mediaController
                activity.mediaController = it.controller
            }
        }
        val state = if (isPlaying) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED
        current.setPlaybackState(
            PlaybackState.Builder()
                .setActions(
                    PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or
                        PlaybackState.ACTION_PLAY_PAUSE,
                )
                .setState(state, PlaybackState.PLAYBACK_POSITION_UNKNOWN, 1f)
                .build(),
        )
        current.isActive = true
    }

    private fun releaseButtons() {
        if (session == null) return
        binding?.activity?.mediaController = musicController
        musicController = null
        session?.release()
        session = null
    }

    private fun maxVolume(): Int = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC)

    private fun brightness(activity: Activity): Double {
        val own = activity.window.attributes.screenBrightness
        if (own >= 0) return own.toDouble()
        val phone = Settings.System.getInt(context.contentResolver, Settings.System.SCREEN_BRIGHTNESS, 128)
        return (phone / 255.0).coerceIn(0.0, 1.0)
    }

    private fun setBrightness(activity: Activity, value: Float) {
        activity.window.attributes = activity.window.attributes.apply { screenBrightness = value }
    }

    private fun pickSubtitle(activity: Activity, result: MethodChannel.Result) {
        if (picking != null) {
            result.success(null)
            return
        }
        // Phones disagree about the type of an SRT file, so the name is checked afterwards.
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        picking = result
        try {
            activity.startActivityForResult(intent, PICK_SUBTITLE)
        } catch (e: android.content.ActivityNotFoundException) {
            picking = null
            result.error("screen", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PICK_SUBTITLE) return false
        val result = picking ?: return true
        picking = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return true
        }
        files.execute {
            try {
                val subtitle = mapOf("name" to nameOf(uri), "text" to textOf(uri))
                mainThread.post { result.success(subtitle) }
            } catch (e: Exception) {
                mainThread.post { result.error("screen", e.message, null) }
            }
        }
        return true
    }

    private fun nameOf(uri: Uri): String =
        context.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
            .orEmpty()

    /** Empty for a file that is far too large, such as a video picked by mistake. */
    private fun textOf(uri: Uri): String {
        val bytes = context.contentResolver.openInputStream(uri)?.use { input ->
            val out = java.io.ByteArrayOutputStream()
            val part = ByteArray(8192)
            while (true) {
                val count = input.read(part)
                if (count < 0) break
                out.write(part, 0, count)
                if (out.size() > MAX_SUBTITLE_BYTES) return ""
            }
            out.toByteArray()
        } ?: throw IOException("The file could not be opened")
        return decode(bytes)
    }

    /** Subtitle files don't say how their letters are stored. Most are UTF-8. */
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
        const val PICK_SUBTITLE = 4207
        const val MAX_SUBTITLE_BYTES = 5 * 1024 * 1024
    }
}
