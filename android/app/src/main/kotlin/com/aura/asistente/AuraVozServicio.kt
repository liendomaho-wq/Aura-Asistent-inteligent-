package com.aura.asistente

import android.content.Intent
import android.os.Bundle
import android.service.voice.VoiceInteractionService
import android.service.voice.VoiceInteractionSession
import android.service.voice.VoiceInteractionSessionService
import android.speech.RecognitionService

/**
 * Permite que Android ofrezca a Aura como asistente digital. Al invocarla,
 * abre la app y pide escuchar. El reconocimiento del sistema no se usa:
 * Aura escucha con Vosk o con el motor de voz del teléfono.
 *
 * Si el fabricante no lista aplicaciones instaladas fuera de Play Store,
 * la pantalla lo dice y abre el ajuste de todos modos.
 */
class AuraVozServicio : VoiceInteractionService()

class AuraSesionVoz : VoiceInteractionSessionService() {
    override fun onNewSession(args: Bundle?): VoiceInteractionSession = AuraSesion(this)
}

class AuraSesion(contexto: android.content.Context) : VoiceInteractionSession(contexto) {
    override fun onShow(args: Bundle?, showFlags: Int) {
        context.startActivity(
            Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                .putExtra(AuraEscuchaService.EXTRA_ESCUCHAR, true),
        )
        hide()
    }
}

/** El XML del asistente exige un RecognitionService. Este no transcribe: lo dice con un error. */
class AuraReconocimiento : RecognitionService() {
    override fun onStartListening(recognizerIntent: Intent?, listener: Callback?) {
        listener?.error(android.speech.SpeechRecognizer.ERROR_CLIENT)
    }

    override fun onCancel(listener: Callback?) {}

    override fun onStopListening(listener: Callback?) {}
}
