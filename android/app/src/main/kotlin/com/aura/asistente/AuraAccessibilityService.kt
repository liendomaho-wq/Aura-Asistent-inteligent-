package com.aura.asistente

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent

/**
 * Servicio de accesibilidad de Aura. En la Fase 1 solo ejecuta acciones
 * globales que el usuario pide en voz alta (bloquear pantalla, abrir el panel
 * de notificaciones o los ajustes rápidos, captura de pantalla, atrás, inicio).
 * No lee el contenido de la pantalla (canRetrieveWindowContent=false).
 */
class AuraAccessibilityService : AccessibilityService() {

    override fun onServiceConnected() {
        super.onServiceConnected()
        instancia = this
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // Sin uso en la Fase 1: no se procesan eventos de otras apps.
    }

    override fun onInterrupt() {}

    override fun onDestroy() {
        if (instancia === this) instancia = null
        super.onDestroy()
    }

    fun ejecutar(accion: Int): Boolean = performGlobalAction(accion)

    companion object {
        @Volatile
        var instancia: AuraAccessibilityService? = null
    }
}
