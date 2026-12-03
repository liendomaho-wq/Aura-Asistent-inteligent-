package com.aura.asistente

import android.app.Activity
import android.app.KeyguardManager
import android.app.admin.DevicePolicyManager
import android.content.Context
import android.hardware.biometrics.BiometricManager
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.wifi.WifiInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Cámara, postura de seguridad y red. Cada campo sale de Android o queda vacío.
 * No hay análisis de malware ni de Play Protect.
 */
class PuenteFase4(private val actividad: Activity) {
    private val contexto: Context = actividad.applicationContext

    fun manejar(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "camaras" -> result.success(camaras())
            "seguridadEquipo" -> result.success(seguridadEquipo())
            "redSegura" -> result.success(redSegura())
            else -> return false
        }
        return true
    }

    private fun camaras(): List<Map<String, Any?>> {
        val gestor = contexto.getSystemService(Context.CAMERA_SERVICE) as CameraManager
        return gestor.cameraIdList.map { id ->
            val rasgos = gestor.getCameraCharacteristics(id)
            val cara = when (rasgos.get(CameraCharacteristics.LENS_FACING)) {
                CameraCharacteristics.LENS_FACING_FRONT -> "frontal"
                CameraCharacteristics.LENS_FACING_BACK -> "trasera"
                CameraCharacteristics.LENS_FACING_EXTERNAL -> "externa"
                else -> "desconocida"
            }
            val focales = rasgos.get(CameraCharacteristics.LENS_INFO_AVAILABLE_FOCAL_LENGTHS)
                ?.joinToString(prefix = "", postfix = "") { it.toString() }
            mapOf(
                "id" to id,
                "cara" to cara,
                "flash" to (rasgos.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true),
                "focales" to focales,
            )
        }
    }

    private fun seguridadEquipo(): Map<String, Any?> {
        val bloqueo = (contexto.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager).isDeviceSecure
        val cifrado = when ((contexto.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager).storageEncryptionStatus) {
            DevicePolicyManager.ENCRYPTION_STATUS_ACTIVE,
            DevicePolicyManager.ENCRYPTION_STATUS_ACTIVE_DEFAULT_KEY,
            DevicePolicyManager.ENCRYPTION_STATUS_ACTIVE_PER_USER,
            -> "activo"
            DevicePolicyManager.ENCRYPTION_STATUS_INACTIVE -> "inactivo"
            DevicePolicyManager.ENCRYPTION_STATUS_UNSUPPORTED -> "no_soportado"
            else -> "desconocido"
        }
        val cr = contexto.contentResolver
        val biometria = if (Build.VERSION.SDK_INT >= 29) biometria() else null
        return mapOf(
            "bloqueo" to bloqueo,
            "cifrado" to cifrado,
            "adb" to (Settings.Global.getInt(cr, Settings.Global.ADB_ENABLED, 0) == 1),
            "desarrollador" to (Settings.Global.getInt(cr, Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 0) == 1),
            "biometria" to biometria,
            "parche" to (Build.VERSION.SECURITY_PATCH),
        )
    }

    private fun biometria(): String? {
        val gestor = contexto.getSystemService(BiometricManager::class.java) ?: return null
        val codigo = if (Build.VERSION.SDK_INT >= 30) {
            gestor.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK)
        } else {
            @Suppress("DEPRECATION")
            gestor.canAuthenticate()
        }
        return when (codigo) {
            BiometricManager.BIOMETRIC_SUCCESS -> "disponible"
            BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> "sin_registrar"
            BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE -> "sin_hardware"
            BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE -> "no_disponible"
            else -> "desconocido"
        }
    }

    private fun redSegura(): Map<String, Any?> {
        val redes = contexto.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val caps = redes.getNetworkCapabilities(redes.activeNetwork)
        val modoDns = Settings.Global.getString(contexto.contentResolver, "private_dns_mode")
        val wifi = tipoWifi()
        return mapOf(
            "vpn" to (caps?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == true),
            "wifi" to (caps?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true),
            "datos" to (caps?.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) == true),
            "dnsPrivado" to modoDns,
            "tipoWifi" to wifi,
        )
    }

    private fun tipoWifi(): String? {
        if (Build.VERSION.SDK_INT < 31) return null
        return try {
            val info = (contexto.getSystemService(Context.WIFI_SERVICE) as WifiManager).connectionInfo
            when (info.currentSecurityType) {
                WifiInfo.SECURITY_TYPE_OPEN -> "abierta"
                WifiInfo.SECURITY_TYPE_WEP -> "wep"
                WifiInfo.SECURITY_TYPE_PSK -> "wpa_personal"
                WifiInfo.SECURITY_TYPE_EAP -> "empresa"
                WifiInfo.SECURITY_TYPE_SAE -> "wpa3"
                WifiInfo.SECURITY_TYPE_OWE -> "owe"
                WifiInfo.SECURITY_TYPE_UNKNOWN -> null
                else -> "otro"
            }
        } catch (_: SecurityException) {
            null
        }
    }
}
