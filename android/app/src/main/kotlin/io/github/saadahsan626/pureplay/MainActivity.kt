package io.github.saadahsan626.pureplay

import android.content.Context
import android.content.res.Configuration
import android.graphics.drawable.Animatable2
import android.graphics.drawable.AnimatedVectorDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import android.os.Bundle
import android.os.Process
import android.os.SystemClock
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.view.ViewTreeObserver
import android.widget.FrameLayout
import android.widget.ImageView
import com.ryanheise.audioservice.AudioServicePlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var legacySplash: View? = null
    private var logoFinished = false
    private var flutterReady = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                holdSystemSplash(coldStart = !startedBefore)
            } else {
                showLegacySplash()
            }
        }
        startedBefore = true
    }

    /** Shared with the playback service, so music goes on after this screen is closed. */
    override fun provideFlutterEngine(context: Context): FlutterEngine =
        AudioServicePlugin.getFlutterEngine(context)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        if (!flutterEngine.plugins.has(MediaChannel::class.java)) {
            flutterEngine.plugins.add(MediaChannel())
        }
        if (!flutterEngine.plugins.has(FilesChannel::class.java)) {
            flutterEngine.plugins.add(FilesChannel())
        }
        if (!flutterEngine.plugins.has(ScreenChannel::class.java)) {
            flutterEngine.plugins.add(ScreenChannel())
        }
    }

    override fun onPictureInPictureModeChanged(isSmall: Boolean, newConfig: Configuration) {
        super.onPictureInPictureModeChanged(isSmall, newConfig)
        val screen = flutterEngine?.plugins?.get(ScreenChannel::class.java) as? ScreenChannel
        screen?.onSmallWindowChanged(isSmall)
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        flutterReady = true
        hideLegacySplashWhenDone()
    }

    /**
     * Android 12 and newer draw the splash themselves and remove it at the app's first frame.
     * Flutter is often ready before the logo has finished, so hold that frame back until then.
     */
    private fun holdSystemSplash(coldStart: Boolean) {
        val now = SystemClock.uptimeMillis()
        val splashStart = if (coldStart) Process.getStartUptimeMillis() else now
        val end = (splashStart + SPLASH_MS).coerceAtMost(now + SPLASH_MS)
        val content = window.decorView
        content.viewTreeObserver.addOnPreDrawListener(object : ViewTreeObserver.OnPreDrawListener {
            override fun onPreDraw(): Boolean {
                if (SystemClock.uptimeMillis() < end) return false
                content.viewTreeObserver.removeOnPreDrawListener(this)
                return true
            }
        })
    }

    /** Android 11 and older can't animate the system splash, so play the same logo here. */
    private fun showLegacySplash() {
        val logo = getDrawable(R.drawable.splash_animated) as AnimatedVectorDrawable
        val size = (LOGO_DP * resources.displayMetrics.density).toInt()
        val splash = FrameLayout(this).apply {
            setBackgroundColor(getColor(R.color.graphite))
            importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS
            addView(
                ImageView(context).apply { setImageDrawable(logo) },
                FrameLayout.LayoutParams(size, size, Gravity.CENTER),
            )
        }
        legacySplash = splash
        addContentView(
            splash,
            ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
            ),
        )
        logo.registerAnimationCallback(object : Animatable2.AnimationCallback() {
            override fun onAnimationEnd(drawable: Drawable?) {
                logoFinished = true
                hideLegacySplashWhenDone()
            }
        })
        splash.post { logo.start() }
    }

    private fun hideLegacySplashWhenDone() {
        val splash = legacySplash ?: return
        if (!logoFinished || !flutterReady) return
        legacySplash = null
        splash.animate()
            .alpha(0f)
            .setDuration(FADE_MS)
            .withEndAction { (splash.parent as? ViewGroup)?.removeView(splash) }
            .start()
    }

    private companion object {
        /** Slightly longer than the 900 ms in splash_animated.xml. */
        const val SPLASH_MS = 1000L
        const val FADE_MS = 200L
        const val LOGO_DP = 288
        var startedBefore = false
    }
}
