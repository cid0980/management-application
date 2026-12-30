package com.frenchmobiles.fm_shop

import android.app.Activity
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/**
 * THE PHONE SAYS IT ALOUD (owner, 30 Dec 2026), channel "fm_shop/voice".
 *
 * The phone's own voice, so nothing is sent anywhere. The voice is started
 * the first time something is said. Answers: "ok", "noVoice" (the phone has
 * no voice for that language yet) or "failed".
 */
class VoiceLink(private val activity: Activity, messenger: BinaryMessenger) {
    private val main = Handler(Looper.getMainLooper())
    private var tts: TextToSpeech? = null
    private var ready = false
    private var starting = false
    private val waiting = mutableListOf<(Boolean) -> Unit>()

    init {
        MethodChannel(messenger, "fm_shop/voice").setMethodCallHandler { call, result ->
            when (call.method) {
                "say" -> whenReady { on ->
                    result.success(
                        if (!on) "failed" else say(
                            call.argument<String>("text") ?: "",
                            call.argument<String>("lang") ?: "en",
                            (call.argument<Double>("rate") ?: 1.0).toFloat(),
                            call.argument<Boolean>("now") ?: false,
                        )
                    )
                }
                "getVoice" -> result.success(
                    try {
                        activity.startActivity(
                            Intent(TextToSpeech.Engine.ACTION_INSTALL_TTS_DATA)
                        )
                        true
                    } catch (e: Exception) {
                        false
                    }
                )
                else -> result.notImplemented()
            }
        }
    }

    private fun whenReady(then: (Boolean) -> Unit) {
        if (ready) {
            then(true)
            return
        }
        waiting.add(then)
        if (starting) return
        starting = true
        tts = TextToSpeech(activity.applicationContext) { status ->
            // May be called before the constructor returns.
            main.post {
                starting = false
                ready = status == TextToSpeech.SUCCESS
                val all = waiting.toList()
                waiting.clear()
                all.forEach { it(ready) }
            }
        }
    }

    private fun say(text: String, lang: String, rate: Float, now: Boolean): String {
        val voice = tts ?: return "failed"
        return try {
            when (voice.setLanguage(Locale(lang, "IN"))) {
                TextToSpeech.LANG_MISSING_DATA, TextToSpeech.LANG_NOT_SUPPORTED -> return "noVoice"
            }
            voice.setSpeechRate(rate)
            val queue = if (now) TextToSpeech.QUEUE_FLUSH else TextToSpeech.QUEUE_ADD
            val said = voice.speak(text, queue, null, "fm${System.nanoTime()}")
            if (said == TextToSpeech.SUCCESS) "ok" else "failed"
        } catch (e: Exception) {
            Log.e("ShopVoice", "say: ${e.message}")
            "failed"
        }
    }

    fun close() {
        ready = false
        try { tts?.shutdown() } catch (_: Exception) {}
        tts = null
    }
}
