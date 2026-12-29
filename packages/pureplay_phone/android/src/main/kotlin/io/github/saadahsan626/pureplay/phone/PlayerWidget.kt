package io.github.saadahsan626.pureplay.phone

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.util.Size
import android.view.KeyEvent
import android.view.View
import android.widget.RemoteViews
import kotlin.concurrent.thread

/** Android calls this when a widget is added, and after the phone restarts. */
class PlayerWidgetReceiver : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val pending = goAsync()
        thread {
            try {
                PlayerWidget.refresh(context)
            } finally {
                pending.finish()
            }
        }
    }
}

/** The song on the home screen. Call it off the main thread, because it reads a picture. */
object PlayerWidget {
    private const val ART_SIZE = 160

    /** False after the app was closed, whatever was saved last. */
    @Volatile
    private var isPlaying = false

    fun show(context: Context, title: String, artist: String, artUri: String, isPlaying: Boolean) {
        this.isPlaying = isPlaying
        saved(context).edit()
            .putString("title", title)
            .putString("artist", artist)
            .putString("artUri", artUri)
            .apply()
        refresh(context)
    }

    fun showPaused(context: Context) {
        isPlaying = false
        refresh(context)
    }

    @Synchronized
    fun refresh(context: Context) {
        val manager = AppWidgetManager.getInstance(context) ?: return
        val widget = ComponentName(context, PlayerWidgetReceiver::class.java)
        if (manager.getAppWidgetIds(widget).isEmpty()) return
        manager.updateAppWidget(widget, views(context))
    }

    private fun saved(context: Context) =
        context.getSharedPreferences("player_widget", Context.MODE_PRIVATE)

    private fun views(context: Context): RemoteViews {
        val song = saved(context)
        val title = song.getString("title", null)
        val views = RemoteViews(context.packageName, R.layout.player_widget)
        views.setTextViewText(R.id.title, title ?: context.getString(R.string.widget_empty))
        views.setTextViewText(R.id.artist, song.getString("artist", null))
        val art = song.getString("artUri", null)?.let { artOf(context, Uri.parse(it)) }
        if (art != null) {
            views.setImageViewBitmap(R.id.art, art)
        } else {
            views.setImageViewResource(R.id.art, R.drawable.widget_note)
        }
        views.setImageViewResource(
            R.id.play,
            if (isPlaying) R.drawable.widget_pause else R.drawable.widget_play,
        )
        views.setContentDescription(
            R.id.play,
            context.getString(if (isPlaying) R.string.widget_pause else R.string.widget_play),
        )
        // The buttons have nothing to play before the first song.
        val buttons = if (title == null) View.GONE else View.VISIBLE
        for ((view, key) in KEYS) {
            views.setViewVisibility(view, buttons)
            views.setOnClickPendingIntent(view, press(context, key))
        }
        context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
            views.setOnClickPendingIntent(
                R.id.root,
                PendingIntent.getActivity(context, 0, it, FLAGS),
            )
        }
        return views
    }

    /** The same as a headphone button, which also works while the app is closed. */
    private fun press(context: Context, key: Int): PendingIntent {
        val intent = Intent(Intent.ACTION_MEDIA_BUTTON)
            .setClassName(context, "com.ryanheise.audioservice.MediaButtonReceiver")
            .putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(KeyEvent.ACTION_DOWN, key))
        return PendingIntent.getBroadcast(context, key, intent, FLAGS)
    }

    private fun artOf(context: Context, uri: Uri): Bitmap? = try {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            context.contentResolver.loadThumbnail(uri, Size(ART_SIZE, ART_SIZE), null)
        } else {
            // An album picture can be large, and a widget may not be.
            val options = BitmapFactory.Options().apply { inSampleSize = 4 }
            context.contentResolver.openInputStream(uri)?.use {
                BitmapFactory.decodeStream(it, null, options)
            }
        }
    } catch (_: Exception) {
        null
    }

    private const val FLAGS = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT

    private val KEYS = mapOf(
        R.id.previous to KeyEvent.KEYCODE_MEDIA_PREVIOUS,
        R.id.play to KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE,
        R.id.next to KeyEvent.KEYCODE_MEDIA_NEXT,
    )
}
