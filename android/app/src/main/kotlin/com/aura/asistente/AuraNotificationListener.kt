package com.aura.asistente

import android.app.Notification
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
                mapOf(
                    "app" to nombreApp,
                    "paquete" to sbn.packageName,
                    "titulo" to titulo,
                    "texto" to texto,
                    "hora" to sbn.postTime,
                )
            }
    }

    companion object {
        @Volatile
        var instancia: AuraNotificationListener? = null
    }
}
