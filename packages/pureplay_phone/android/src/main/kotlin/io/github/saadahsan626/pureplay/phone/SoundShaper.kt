package io.github.saadahsan626.pureplay.phone

import android.content.Context
import android.media.AudioManager
import android.media.audiofx.Equalizer
import kotlin.math.roundToInt

/** The phone's own equaliser, on the sound of one player. */
class SoundShaper {
    private var equalizer: Equalizer? = null
    private var session = 0

    fun describe(context: Context): Map<String, Any> {
        equalizer?.let { return describe(it) }
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        // On an unused session, so nothing that plays is changed.
        val probe = Equalizer(0, audio.generateAudioSessionId())
        return try {
            describe(probe)
        } finally {
            probe.release()
        }
    }

    fun apply(sessionId: Int, gains: List<Double>) {
        if (equalizer == null || session != sessionId) {
            remove()
            equalizer = Equalizer(0, sessionId)
            session = sessionId
        }
        val current = equalizer ?: return
        val (lowest, highest) = current.bandLevelRange
        for (band in 0 until minOf(gains.size, current.numberOfBands.toInt())) {
            val level = (gains[band] * 100).roundToInt().coerceIn(lowest.toInt(), highest.toInt())
            current.setBandLevel(band.toShort(), level.toShort())
        }
        current.enabled = true
    }

    fun remove() {
        equalizer?.release()
        equalizer = null
    }

    /** Android counts in hundredths of a decibel and thousandths of a hertz. */
    private fun describe(equalizer: Equalizer): Map<String, Any> = mapOf(
        "minGain" to equalizer.bandLevelRange[0] / 100.0,
        "maxGain" to equalizer.bandLevelRange[1] / 100.0,
        "frequencies" to List(equalizer.numberOfBands.toInt()) {
            equalizer.getCenterFreq(it.toShort()) / 1000.0
        },
    )
}
