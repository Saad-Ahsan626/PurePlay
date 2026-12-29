package io.github.saadahsan626.pureplay

import android.app.Activity
import android.app.PendingIntent
import android.app.PictureInPictureParams
import android.app.RemoteAction
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.graphics.drawable.Icon
import android.media.AudioManager
import android.media.session.MediaController
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Rational
import android.view.WindowManager
import androidx.annotation.RequiresApi
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import kotlin.math.roundToInt

/** Brightness, volume, headphone buttons and the small window, for the video player. */
class ScreenChannel :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler {
    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private val mainThread = Handler(Looper.getMainLooper())
    private var binding: ActivityPluginBinding? = null
    private var session: MediaSession? = null
    private var musicController: MediaController? = null

    // The small window, which Android calls picture in picture.
    private var hasSmallWindow = false
    private var opensWhenLeaving = false
    private var isPlaying = false
    private var shape = Rational(16, 9)
    private val leaving = PluginRegistry.UserLeaveHintListener(::onLeaving)
    private val smallWindowButton = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) =
            channel.invokeMethod(if (isPlaying) "pause" else "play", null)
    }

    private val audio get() = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "pureplay/screen")
        channel.setMethodCallHandler(this)
        hasSmallWindow = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            context.packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)
        ContextCompat.registerReceiver(
            context,
            smallWindowButton,
            IntentFilter(PLAY_PAUSE),
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        context.unregisterReceiver(smallWindowButton)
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
            "setSmallWindow" -> {
                setSmallWindow(
                    activity,
                    Rational(call.argument<Int>("width")!!, call.argument<Int>("height")!!),
                    call.argument<Boolean>("whenLeaving")!!,
                )
                result.success(null)
            }
            "openSmallWindow" -> result.success(openSmallWindow(activity))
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
                        if (canBeSeen()) {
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
        this.isPlaying = isPlaying
        binding?.activity?.let(::updateSmallWindow)
    }

    private fun releaseButtons() {
        if (session == null) return
        binding?.activity?.mediaController = musicController
        musicController = null
        session?.release()
        session = null
        isPlaying = false
        opensWhenLeaving = false
        binding?.activity?.let(::updateSmallWindow)
    }

    private fun canBeSeen(): Boolean {
        val activity = binding?.activity ?: return false
        return activity.hasWindowFocus() || (hasSmallWindow && activity.isInPictureInPictureMode)
    }

    private fun setSmallWindow(activity: Activity, shape: Rational, whenLeaving: Boolean) {
        // Android refuses anything narrower or wider.
        this.shape = when {
            shape < NARROWEST -> NARROWEST
            shape > WIDEST -> WIDEST
            else -> shape
        }
        opensWhenLeaving = whenLeaving
        updateSmallWindow(activity)
    }

    private fun openSmallWindow(activity: Activity): Boolean {
        if (!hasSmallWindow || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return try {
            activity.enterPictureInPictureMode(smallWindow())
        } catch (_: IllegalStateException) {
            false
        }
    }

    private fun updateSmallWindow(activity: Activity) {
        if (!hasSmallWindow || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        try {
            activity.setPictureInPictureParams(smallWindow())
        } catch (_: IllegalStateException) {
            // The screen is closing.
        }
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private fun smallWindow(): PictureInPictureParams {
        val icon = if (isPlaying) R.drawable.ic_pause else R.drawable.ic_play
        val label = if (isPlaying) "Pause" else "Play"
        val button = RemoteAction(
            Icon.createWithResource(context, icon),
            label,
            label,
            PendingIntent.getBroadcast(
                context,
                0,
                Intent(PLAY_PAUSE).setPackage(context.packageName),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            ),
        )
        val window = PictureInPictureParams.Builder().setAspectRatio(shape).setActions(listOf(button))
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            window.setAutoEnterEnabled(opensWhenLeaving && isPlaying)
        }
        return window.build()
    }

    /** Android 12 and newer open the small window by themselves. */
    private fun onLeaving() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S || !opensWhenLeaving || !isPlaying) return
        binding?.activity?.let(::openSmallWindow)
    }

    fun onSmallWindowChanged(isSmall: Boolean) =
        channel.invokeMethod("smallWindow", isSmall)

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

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addOnUserLeaveHintListener(leaving)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onDetachedFromActivity() {
        binding?.removeOnUserLeaveHintListener(leaving)
        binding = null
    }

    private companion object {
        const val PLAY_PAUSE = "io.github.saadahsan626.pureplay.PLAY_PAUSE"
        val NARROWEST = Rational(100, 239)
        val WIDEST = Rational(239, 100)
    }
}
