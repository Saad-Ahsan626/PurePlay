package io.github.saadahsan626.pureplay

import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Answers media requests from Dart. All reading happens off the main thread.
 * It lives as long as the Flutter engine, which can outlive the screen.
 */
class MediaChannel : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var reader: MediaReader
    private lateinit var channel: MethodChannel
    private val mainThread = Handler(Looper.getMainLooper())

    // Separate pools, so a long queue of images never delays the lists.
    private val lists = Executors.newSingleThreadExecutor()
    private val images = Executors.newFixedThreadPool(3)

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        reader = MediaReader(binding.applicationContext)
        channel = MethodChannel(binding.binaryMessenger, "pureplay/media")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        lists.shutdownNow()
        images.shutdownNow()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getSdkVersion" -> result.success(Build.VERSION.SDK_INT)
            "getSongs" -> run(lists, result) { reader.songs() }
            "getVideos" -> run(lists, result) { reader.videos() }
            "getSongArtwork" -> run(images, result) {
                reader.songArtwork(call.long("id"), call.long("albumId"), call.long("size").toInt())
            }
            "getVideoThumbnail" -> run(images, result) {
                reader.videoThumbnail(call.long("id"), call.long("size").toInt())
            }
            else -> result.notImplemented()
        }
    }

    private fun run(pool: ExecutorService, result: MethodChannel.Result, work: () -> Any?) {
        pool.execute {
            try {
                val value = work()
                mainThread.post { result.success(value) }
            } catch (e: SecurityException) {
                mainThread.post { result.error("permission", e.message, null) }
            } catch (e: Exception) {
                mainThread.post { result.error("media", e.message, null) }
            }
        }
    }

    // Dart sends small numbers as Int and large ones as Long.
    private fun MethodCall.long(name: String): Long =
        requireNotNull(argument<Number>(name)) { "Missing $name" }.toLong()
}
