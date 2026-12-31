package com.frenchmobiles.fm_shop

import android.app.Activity
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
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
 *
 * "say" answers as soon as the voice has taken the words. With "heard" it
 * answers only once the sound comes out, which can be seconds later, and
 * "finished" answers when that sound has ended.
 */
class VoiceLink(private val activity: Activity, messenger: BinaryMessenger) {
    private val main = Handler(Looper.getMainLooper())
    private var tts: TextToSpeech? = null
    private var ready = false
    private var starting = false
    private val waiting = mutableListOf<(Boolean) -> Unit>()

    /** One thing being said that a button waits for. Main thread only. */
    private class Sound(val id: String, var answer: MethodChannel.Result?) {
        var started = false
        var hasAudio = false
        var over = false
        var onOver: MethodChannel.Result? = null
    }

    private var sound: Sound? = null

    init {
        MethodChannel(messenger, "fm_shop/voice").setMethodCallHandler { call, result ->
            when (call.method) {
                "say" -> whenReady { on ->
                    val id = "fm${System.nanoTime()}"
                    val heard = call.argument<Boolean>("heard") ?: false
                    if (heard) {
                        // Only the newest one is waited for.
                        end(sound, "ok")
                        sound = Sound(id, result)
                    }
                    val said = if (!on) "failed" else say(
                        call.argument<String>("text") ?: "",
                        call.argument<String>("lang") ?: "en",
                        (call.argument<Double>("rate") ?: 1.0).toFloat(),
                        call.argument<Boolean>("now") ?: false,
                        id,
                    )
                    if (!heard) {
                        result.success(said)
                    } else if (said != "ok") {
                        end(sound, said)
                    } else {
                        // Never leave the button turning for ever.
                        main.postDelayed({
                            val s = sound
                            if (s != null && s.id == id && s.answer != null) {
                                try { tts?.stop() } catch (_: Exception) {}
                                end(s, "failed")
                            }
                        }, 20000)
                    }
                }
                "finished" -> {
                    val s = sound
                    if (s == null || s.over) {
                        result.success(null)
                    } else {
                        s.onOver?.success(null)
                        s.onOver = result
                    }
                }
                // Somebody is about to speak to the microphone.
                "stop" -> {
                    try { tts?.stop() } catch (_: Exception) {}
                    end(sound, "ok")
                    result.success(null)
                }
                // The page is open: start the voice now, so Play is quicker.
                "warm" -> whenReady { on ->
                    try {
                        if (on) tts?.setLanguage(
                            Locale(call.argument<String>("lang") ?: "en", "IN")
                        )
                    } catch (_: Exception) {}
                    result.success(null)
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

    /** Called on the voice's own threads, so each is handed to the main one. */
    private val progress = object : UtteranceProgressListener() {
        private fun on(id: String?, then: (Sound) -> Unit) {
            main.post {
                val s = sound
                if (s != null && s.id == id) then(s)
            }
        }

        // The voice says "start" when the words are taken up; the sound itself
        // is there once there is audio to play as well.
        private fun heard(s: Sound) {
            if (!s.started || !s.hasAudio) return
            s.answer?.success("ok")
            s.answer = null
        }

        override fun onStart(id: String?) = on(id) { it.started = true; heard(it) }

        override fun onAudioAvailable(id: String?, audio: ByteArray?) =
            on(id) { it.hasAudio = true; heard(it) }

        override fun onDone(id: String?) = on(id) { end(it, "ok") }

        override fun onStop(id: String?, interrupted: Boolean) = on(id) { end(it, "ok") }

        @Deprecated("Deprecated in Java")
        override fun onError(id: String?) = on(id) { end(it, "failed") }
    }

    private fun end(s: Sound?, how: String) {
        if (s == null) return
        s.over = true
        s.answer?.success(how)
        s.answer = null
        s.onOver?.success(null)
        s.onOver = null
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
                if (ready) tts?.setOnUtteranceProgressListener(progress)
                val all = waiting.toList()
                waiting.clear()
                all.forEach { it(ready) }
            }
        }
    }

    private fun say(text: String, lang: String, rate: Float, now: Boolean, id: String): String {
        val voice = tts ?: return "failed"
        return try {
            when (voice.setLanguage(Locale(lang, "IN"))) {
                TextToSpeech.LANG_MISSING_DATA, TextToSpeech.LANG_NOT_SUPPORTED -> return "noVoice"
            }
            voice.setSpeechRate(rate)
            val queue = if (now) TextToSpeech.QUEUE_FLUSH else TextToSpeech.QUEUE_ADD
            val said = voice.speak(text, queue, null, id)
            if (said == TextToSpeech.SUCCESS) "ok" else "failed"
        } catch (e: Exception) {
            Log.e("ShopVoice", "say: ${e.message}")
            "failed"
        }
    }

    fun close() {
        ready = false
        end(sound, "failed")
        try { tts?.shutdown() } catch (_: Exception) {}
        tts = null
    }
}
