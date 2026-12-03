package com.aura.asistente

import android.content.Context
import android.telecom.Call
import android.telecom.CallScreeningService

/**
 * Aplica solo las reglas que el usuario guardó: números concretos y, si lo
 * pidió, las llamadas sin número. No hay lista de spam ni base de datos externa.
 */
class AuraFiltroLlamadas : CallScreeningService() {
    override fun onScreenCall(callDetails: Call.Details) {
        val numero = callDetails.handle?.schemeSpecificPart
        val silenciar = ReglasLlamada.silenciar(this, numero)
        respondToCall(
            callDetails,
            CallResponse.Builder()
                .setDisallowCall(silenciar)
                .setRejectCall(silenciar)
                .setSkipCallLog(false)
                .setSkipNotification(silenciar)
                .build(),
        )
    }
}

object ReglasLlamada {
    private const val PREFS = "aura_filtro"
    private const val DESCONOCIDOS = "desconocidos"
    private const val NUMEROS = "numeros"

    fun guardar(contexto: Context, desconocidos: Boolean, numeros: List<String>) {
        contexto.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean(DESCONOCIDOS, desconocidos)
            .putStringSet(NUMEROS, numeros.map { digitos(it) }.filter { it.isNotEmpty() }.toSet())
            .apply()
    }

    fun leer(contexto: Context): Map<String, Any> {
        val prefs = contexto.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return mapOf(
            "desconocidos" to prefs.getBoolean(DESCONOCIDOS, false),
            "numeros" to (prefs.getStringSet(NUMEROS, emptySet())?.toList() ?: emptyList()),
        )
    }

    fun silenciar(contexto: Context, numero: String?): Boolean {
        val prefs = contexto.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val n = digitos(numero)
        if (n.isEmpty()) return prefs.getBoolean(DESCONOCIDOS, false)
        val lista = prefs.getStringSet(NUMEROS, emptySet()) ?: emptySet()
        return lista.any { b ->
            b.isNotEmpty() && (n == b || (n.length >= 7 && b.length >= 7 && (n.endsWith(b) || b.endsWith(n))))
        }
    }

    private fun digitos(numero: String?): String {
        val crudo = numero?.filter { it.isDigit() } ?: ""
        return if (crudo.startsWith("0")) crudo.drop(1) else crudo
    }
}
