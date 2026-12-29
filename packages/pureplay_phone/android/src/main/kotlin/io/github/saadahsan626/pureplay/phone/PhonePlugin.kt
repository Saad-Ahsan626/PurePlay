package io.github.saadahsan626.pureplay.phone

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/** Answers Dart, also when music was started without opening the app. */
class PhonePlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private val mainThread = Handler(Looper.getMainLooper())
    private val sound = SoundShaper()

    // One at a time, so an older song never replaces a newer one.
    private val work = Executors.newSingleThreadExecutor()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "pureplay/phone")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        work.execute {
            sound.remove()
            // Nothing can be playing any more.
            PlayerWidget.showPaused(context)
        }
        work.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getEqualiser" -> run(result) { sound.describe(context) }
            "setEqualiser" -> run(result) {
                sound.apply(call.argument<Int>("sessionId")!!, call.argument<List<Double>>("gains")!!)
            }
            "removeEqualiser" -> run(result) { sound.remove() }
            "updateWidget" -> run(result) {
                PlayerWidget.show(
                    context,
                    title = call.argument<String>("title")!!,
                    artist = call.argument<String>("artist")!!,
                    artUri = call.argument<String>("artUri")!!,
                    isPlaying = call.argument<Boolean>("isPlaying")!!,
                )
            }
            else -> result.notImplemented()
        }
    }

    private fun run(result: MethodChannel.Result, action: () -> Any?) {
        work.execute {
            // Phones report a missing equaliser in many ways, some of them as errors.
            try {
                val value = action().takeUnless { it is Unit }
                mainThread.post { result.success(value) }
            } catch (e: Throwable) {
                mainThread.post { result.error("phone", e.message, null) }
            }
        }
    }
}
