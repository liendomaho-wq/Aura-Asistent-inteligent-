package com.aura.asistente

import android.accessibilityservice.AccessibilityService
import android.os.Bundle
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

    fun tocarTexto(buscado: String): String {
        val raiz = rootInActiveWindow ?: throw ErrorAura("SIN_VENTANA", "No hay una ventana. Active Accesibilidad.")
        val nodo = buscar(raiz, buscado, 0)
        val ok = nodo?.performAction(AccessibilityNodeInfo.ACTION_CLICK) == true
        raiz.recycle()
        if (nodo == null) throw ErrorAura("NO_ENCONTRADO", "No vi un control con el texto «$buscado». No pulsé nada.")
        if (!ok) throw ErrorAura("NO_PULSABLE", "Vi «$buscado» pero Android no dejó pulsarlo.")
        return "Pulsé «$buscado»."
    }

    fun escribirEnCampo(texto: String): String {
        val raiz = rootInActiveWindow ?: throw ErrorAura("SIN_VENTANA", "No hay una ventana. Active Accesibilidad.")
        val campo = raiz.findFocus(AccessibilityNodeInfo.FOCUS_INPUT)
        raiz.recycle()
        if (campo == null) throw ErrorAura("SIN_CAMPO", "No hay un campo con el foco. No escribí.")
        val args = Bundle()
        args.putCharSequence(AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE, texto)
        val ok = campo.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT, args)
        campo.recycle()
        if (!ok) throw ErrorAura("NO_ESCRIBIO", "Android no dejó escribir en ese campo.")
        return "Escribí en el campo con el foco."
    }

    private fun buscar(nodo: AccessibilityNodeInfo, buscado: String, profundidad: Int): AccessibilityNodeInfo? {
        if (profundidad > 14) return null
        val texto = nodo.text?.toString() ?: ""
        val descripcion = nodo.contentDescription?.toString() ?: ""
        if (texto.contains(buscado, true) || descripcion.contains(buscado, true)) return nodo
        for (i in 0 until nodo.childCount) {
            val hijo = nodo.getChild(i) ?: continue
            val hallado = buscar(hijo, buscado, profundidad + 1)
            if (hallado != null) return hallado
            hijo.recycle()
        }
        return null
    }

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
