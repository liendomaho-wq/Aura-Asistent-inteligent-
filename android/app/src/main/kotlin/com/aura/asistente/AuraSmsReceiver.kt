package com.aura.asistente

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.speech.tts.TextToSpeech
import java.util.Locale

/**
 * Lee en voz un SMS solo si el usuario activó la opción. No guarda el texto.
 */
class AuraSmsReceiver : BroadcastReceiver() {
    override fun onReceive(contexto: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
        val prefs = contexto.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        if (!prefs.getBoolean("flutter.leer_sms", false)) return
        val mensajes = Telephony.Sms.Intents.getMessagesFromIntent(intent)
        val cuerpo = mensajes.joinToString(" ") { it.messageBody ?: "" }.trim()
        if (cuerpo.isEmpty()) return
        lateinit var voz: TextToSpeech
        voz = TextToSpeech(contexto) { estado ->
            if (estado != TextToSpeech.SUCCESS) return@TextToSpeech
            voz.language = Locale("es", "ES")
            voz.setOnUtteranceProgressListener(object : android.speech.tts.UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {}
                override fun onDone(utteranceId: String?) { voz.shutdown() }
                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) { voz.shutdown() }
            })
            voz.speak(cuerpo.take(280), TextToSpeech.QUEUE_FLUSH, null, "aura-sms")
        }
    }
}
