package com.aura.asistente

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

/**
 * Acciones globales y, solo cuando Flutter lo pide, el texto visible.
 * Los eventos no se guardan.
 */
class AuraAccessibilityService : AccessibilityService() {

    override fun onServiceConnected() {
        super.onServiceConnected()
        instancia = this
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // No se almacenan. La lectura ocurre solo en [leerVentana].
    }

    override fun onInterrupt() {}

    override fun onDestroy() {
        if (instancia === this) instancia = null
        super.onDestroy()
    }

    fun ejecutar(accion: Int): Boolean = performGlobalAction(accion)

    fun leerVentana(): Map<String, Any?> {
        val raiz = rootInActiveWindow ?: throw ErrorAura(
            "SIN_VENTANA",
            "No hay una ventana legible. Si acaba de activar Accesibilidad, desactívela y actívela de nuevo: el servicio ahora puede leer el texto visible.",
        )
        val textos = mutableListOf<String>()
        val paquete = raiz.packageName?.toString() ?: ""
        try {
            recoger(raiz, textos, 0)
        } finally {
            raiz.recycle()
        }
        return mapOf("paquete" to paquete, "textos" to textos)
    }

    private fun recoger(nodo: AccessibilityNodeInfo, salida: MutableList<String>, profundidad: Int) {
        if (salida.size >= 40 || profundidad > 14) return
        val texto = nodo.text?.toString()?.trim().orEmpty()
        if (texto.isNotEmpty()) salida.add(texto)
        val descripcion = nodo.contentDescription?.toString()?.trim().orEmpty()
        if (descripcion.isNotEmpty() && descripcion != texto) salida.add(descripcion)
        for (i in 0 until nodo.childCount) {
            val hijo = nodo.getChild(i) ?: continue
            recoger(hijo, salida, profundidad + 1)
            hijo.recycle()
        }
    }

    companion object {
        @Volatile
        var instancia: AuraAccessibilityService? = null
    }
}
