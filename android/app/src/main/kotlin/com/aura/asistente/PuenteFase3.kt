package com.aura.asistente

import android.app.Activity
import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorManager
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager
import android.os.SystemClock
import android.provider.Settings
import android.view.WindowManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Salud del sistema, ajustes de accesibilidad y lectura puntual de la ventana.
 * Cada valor sale de Android o se omite.
 */
class PuenteFase3(private val actividad: Activity) {
    private val contexto: Context = actividad.applicationContext

    fun manejar(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "saludSistema" -> result.success(saludSistema())
            "accesibilidadSistema" -> result.success(accesibilidadSistema())
            "fijarEscalaTexto" -> result.success(fijarEscalaTexto(call.argument<Double>("escala") ?: 1.0))
            "leerVentana" -> result.success(leerVentana())
            "sensores" -> result.success(sensores())
            else -> return false
        }
        return true
    }

    private fun saludSistema(): Map<String, Any?> {
        val energia = contexto.getSystemService(Context.POWER_SERVICE) as PowerManager
        val bateria = contexto.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val corriente = bateria.getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW)
        val tiempo = if (Build.VERSION.SDK_INT >= 28) bateria.computeChargeTimeRemaining() else -1L
        val termico = if (Build.VERSION.SDK_INT >= 29) nombreTermico(energia.currentThermalStatus) else null
        val metricas = actividad.resources.displayMetrics
        val hercios = if (Build.VERSION.SDK_INT >= 30) {
            actividad.display?.refreshRate
        } else {
            @Suppress("DEPRECATION")
            (contexto.getSystemService(Context.WINDOW_SERVICE) as WindowManager).defaultDisplay.refreshRate
        }
        val apk = runCatching {
            val info = contexto.packageManager.getApplicationInfo(contexto.packageName, 0)
            File(info.sourceDir).length()
        }.getOrNull()
        return mapOf(
            "termico" to termico,
            "corrienteMicroamperios" to if (corriente == Int.MIN_VALUE) null else corriente,
            "milisegundosParaCargar" to if (tiempo < 0) null else tiempo,
            "encendidoMs" to SystemClock.elapsedRealtime(),
            "anchoPx" to metricas.widthPixels,
            "altoPx" to metricas.heightPixels,
            "densidad" to metricas.density,
            "hercios" to hercios,
            "apkBytes" to apk,
            "versionAndroid" to Build.VERSION.RELEASE,
            "sdk" to Build.VERSION.SDK_INT,
            "fabricante" to Build.MANUFACTURER,
            "modelo" to Build.MODEL,
        )
    }

    private fun nombreTermico(estado: Int): String = when (estado) {
        PowerManager.THERMAL_STATUS_NONE -> "normal"
        PowerManager.THERMAL_STATUS_LIGHT -> "leve"
        PowerManager.THERMAL_STATUS_MODERATE -> "moderado"
        PowerManager.THERMAL_STATUS_SEVERE -> "severo"
        PowerManager.THERMAL_STATUS_CRITICAL -> "critico"
        PowerManager.THERMAL_STATUS_EMERGENCY -> "emergencia"
        PowerManager.THERMAL_STATUS_SHUTDOWN -> "apagado"
        else -> "desconocido"
    }

    private fun accesibilidadSistema(): Map<String, Any?> {
        val cr = contexto.contentResolver
        val servicios = Settings.Secure.getString(cr, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES) ?: ""
        val talkback = servicios.contains("talkback", ignoreCase = true)
        val negrita = if (Build.VERSION.SDK_INT >= 31) {
            Settings.Secure.getInt(cr, "font_weight_adjustment", 0)
        } else {
            null
        }
        return mapOf(
            "escalaTexto" to Settings.System.getFloat(cr, Settings.System.FONT_SCALE, 1f),
            "escalaAnimacion" to Settings.Global.getFloat(cr, Settings.Global.ANIMATOR_DURATION_SCALE, 1f),
            "talkback" to talkback,
            "contrasteAlto" to (Settings.Secure.getInt(cr, "high_text_contrast_enabled", 0) == 1),
            "negrita" to negrita,
            "puedeEscribir" to Settings.System.canWrite(contexto),
            "servicios" to servicios.split(':').filter { it.isNotBlank() }.take(8),
        )
    }

    private fun fijarEscalaTexto(escala: Double): Double {
        if (!Settings.System.canWrite(contexto)) {
            throw ErrorAura("SIN_ACCESO", "Sin permiso para modificar ajustes del sistema no cambio el tamaño del texto.")
        }
        val valor = escala.toFloat().coerceIn(0.85f, 1.30f)
        val escrito = Settings.System.putFloat(contexto.contentResolver, Settings.System.FONT_SCALE, valor)
        if (!escrito) throw ErrorAura("FALLO", "Android no aceptó el tamaño del texto.")
        return valor.toDouble()
    }

    private fun leerVentana(): Map<String, Any?> {
        val servicio = AuraAccessibilityService.instancia
            ?: throw ErrorAura(
                "SIN_ACCESO",
                "El servicio de accesibilidad no está activo. Si lo activó antes de esta versión, desactívelo y actívelo de nuevo.",
            )
        return servicio.leerVentana()
    }

    private fun sensores(): List<String> {
        val gestor = contexto.getSystemService(Context.SENSOR_SERVICE) as SensorManager
        return gestor.getSensorList(Sensor.TYPE_ALL).map { it.name }.distinct().take(40)
    }
}
