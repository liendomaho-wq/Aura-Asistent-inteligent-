package com.aura.asistente

import android.app.Notification
import android.app.RemoteInput
import android.content.Intent
import android.os.Bundle
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/**
 * Servicio de lectura de notificaciones. Solo funciona si el usuario concede
 * "Acceso a notificaciones" en Ajustes (en APK instalados fuera de Play Store,
 * Android 13+ exige antes "Permitir ajustes restringidos").
 *
 * No se guarda nada en disco: Aura consulta las notificaciones activas en el
 * momento en que el usuario lo pide.
 */
class AuraNotificationListener : NotificationListenerService() {

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null || sbn.packageName == packageName) return
        val titulo = sbn.notification.extras.getCharSequence(android.app.Notification.EXTRA_TITLE)?.toString() ?: return
        val paquete = sbn.packageName.lowercase()
        if (paquete.contains("workana") || titulo.lowercase().contains("workana")) {
            avisarWorkana(titulo)
        }
        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
        if (prefs.getBoolean("flutter.modo_conduccion", false)) {
            hablarTitulo(titulo)
        }
    }

    private fun avisarWorkana(titulo: String) {
        val canal = "aura_workana"
        val gestor = getSystemService(android.app.NotificationManager::class.java)
        if (android.os.Build.VERSION.SDK_INT >= 26) {
            gestor.createNotificationChannel(
                android.app.NotificationChannel(canal, "Avisos de Workana", android.app.NotificationManager.IMPORTANCE_DEFAULT),
            )
        }
        val aviso = android.app.Notification.Builder(this, canal)
            .setSmallIcon(android.R.drawable.stat_notify_chat)
            .setContentTitle("Workana")
            .setContentText(titulo.take(120))
            .build()
        gestor.notify(7101, aviso)
    }

    private fun hablarTitulo(titulo: String) {
        lateinit var voz: android.speech.tts.TextToSpeech
        voz = android.speech.tts.TextToSpeech(this) { estado ->
            if (estado != android.speech.tts.TextToSpeech.SUCCESS) return@TextToSpeech
            voz.speak(titulo.take(120), android.speech.tts.TextToSpeech.QUEUE_ADD, null, "aura-conducir")
        }
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        instancia = this
    }

    override fun onListenerDisconnected() {
        instancia = null
        super.onListenerDisconnected()
    }

    override fun onDestroy() {
        if (instancia === this) instancia = null
        super.onDestroy()
    }

    /** Devuelve las notificaciones visibles ahora mismo, sin las propias ni las permanentes del sistema. */
    fun notificacionesActivas(): List<Map<String, Any?>> {
        val activas: Array<StatusBarNotification> = try {
            activeNotifications ?: emptyArray()
        } catch (e: SecurityException) {
            emptyArray()
        }
        val pm = packageManager
        return activas
            .filter { it.packageName != packageName && !it.isOngoing }
            .sortedByDescending { it.postTime }
            .take(30)
            .map { sbn ->
                val extras = sbn.notification.extras
                val titulo = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()
                val texto = (extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
                    ?: extras.getCharSequence(Notification.EXTRA_TEXT))?.toString()
                val nombreApp = try {
                    pm.getApplicationLabel(pm.getApplicationInfo(sbn.packageName, 0)).toString()
                } catch (e: Exception) {
                    sbn.packageName
                }
                val puedeResponder = sbn.notification.actions?.any { accion ->
                    accion.remoteInputs?.isNotEmpty() == true
                } == true
                mapOf(
                    "app" to nombreApp,
                    "paquete" to sbn.packageName,
                    "titulo" to titulo,
                    "texto" to texto,
                    "hora" to sbn.postTime,
                    "clave" to sbn.key,
                    "puedeResponder" to puedeResponder,
                )
            }
    }

    /**
     * Envía una respuesta solo si la notificación trae una acción con RemoteInput.
     * No inventa un chat: si la app no ofrece responder, se dice.
     */
    fun responder(clave: String, texto: String) {
        val sbn = activeNotifications?.firstOrNull { it.key == clave }
            ?: throw ErrorAura("NO_ENCONTRADA", "Esa notificación ya no está activa.")
        val accion = sbn.notification.actions?.firstOrNull { it.remoteInputs?.isNotEmpty() == true }
            ?: throw ErrorAura("SIN_RESPUESTA", "Esta notificación no ofrece un campo de respuesta.")
        val entradas = accion.remoteInputs ?: throw ErrorAura("SIN_RESPUESTA", "Esta notificación no ofrece un campo de respuesta.")
        val resultados = Bundle()
        for (entrada in entradas) {
            resultados.putCharSequence(entrada.resultKey, texto)
        }
        val intento = Intent()
        RemoteInput.addResultsToIntent(entradas, intento, resultados)
        accion.actionIntent.send(this, 0, intento)
    }

    companion object {
        @Volatile
        var instancia: AuraNotificationListener? = null
    }
}
