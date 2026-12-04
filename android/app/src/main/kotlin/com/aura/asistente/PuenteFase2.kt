package com.aura.asistente

import android.Manifest
import android.app.Activity
import android.app.role.RoleManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.session.MediaController
import android.media.session.MediaSessionManager
import android.net.Uri
import android.os.Build
import android.provider.CallLog
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Capacidades de la versión 1.1 que no tienen un plugin fiable.
 * Devuelve true si el método era suyo.
 */
class PuenteFase2(private val actividad: Activity) {
    private val contexto: Context = actividad.applicationContext

    fun manejar(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "registroLlamadas" -> result.success(registroLlamadas())
            "reglasLlamada" -> result.success(ReglasLlamada.leer(contexto))
            "guardarReglasLlamada" -> {
                ReglasLlamada.guardar(
                    contexto,
                    call.argument<Boolean>("desconocidos") ?: false,
                    call.argument<List<String>>("numeros") ?: emptyList(),
                )
                result.success(true)
            }
            "pedirRolLlamadas" -> result.success(pedirRolLlamadas())
            "responderNotificacion" -> {
                responder(call.argument<String>("clave") ?: "", call.argument<String>("texto") ?: "")
                result.success(true)
            }
            "musica" -> result.success(musica(call.argument<String>("accion") ?: "estado"))
            "iniciarEscucha" -> {
                AuraEscuchaService.iniciar(contexto)
                result.success(mapDeEscucha())
            }
            "detenerEscucha" -> {
                AuraEscuchaService.detener(contexto)
                result.success(false)
            }
            "estadoEscucha" -> result.success(mapDeEscucha())
            "abrirAsistente" -> result.success(abrirAsistente())
            "esAsistente" -> result.success(esAsistente())
            "compartidoPendiente" -> result.success(compartidoPendiente())
            "pedirEscuchar" -> result.success(pedirEscuchar())
            "pedirPermiso" -> pedirPermiso(call.argument<String>("permiso") ?: "", result)
            else -> return false
        }
        return true
    }

    fun resolverPermiso(concedido: Boolean) {
        val pendiente = permisoPendiente
        permisoPendiente = null
        pendiente?.success(concedido)
    }

    private fun registroLlamadas(): List<Map<String, Any?>> {
        if (contexto.checkSelfPermission(Manifest.permission.READ_CALL_LOG) != PackageManager.PERMISSION_GRANTED) {
            throw ErrorAura("SIN_PERMISO", "Sin el permiso de registro de llamadas no puedo mostrarlas.")
        }
        val cursor = contexto.contentResolver.query(
            CallLog.Calls.CONTENT_URI,
            arrayOf(CallLog.Calls.NUMBER, CallLog.Calls.CACHED_NAME, CallLog.Calls.TYPE, CallLog.Calls.DATE, CallLog.Calls.DURATION),
            null,
            null,
            "${CallLog.Calls.DATE} DESC",
        ) ?: return emptyList()
        val lista = mutableListOf<Map<String, Any?>>()
        cursor.use {
            while (it.moveToNext() && lista.size < 20) {
                val tipo = when (it.getInt(2)) {
                    CallLog.Calls.INCOMING_TYPE -> "entrante"
                    CallLog.Calls.OUTGOING_TYPE -> "saliente"
                    CallLog.Calls.MISSED_TYPE -> "perdida"
                    CallLog.Calls.REJECTED_TYPE -> "rechazada"
                    else -> "otra"
                }
                lista.add(
                    mapOf(
                        "numero" to it.getString(0),
                        "nombre" to it.getString(1),
                        "tipo" to tipo,
                        "fecha" to it.getLong(3),
                        "duracion" to it.getLong(4),
                    ),
                )
            }
        }
        return lista
    }

    private fun pedirRolLlamadas(): String {
        if (Build.VERSION.SDK_INT < 29) {
            throw ErrorAura("NO_DISPONIBLE", "El rol de filtro de llamadas existe desde Android 10.")
        }
        val roles = contexto.getSystemService(RoleManager::class.java)
        if (!roles.isRoleAvailable(RoleManager.ROLE_CALL_SCREENING)) {
            throw ErrorAura("NO_DISPONIBLE", "Este Android no ofrece el filtro de llamadas a las aplicaciones.")
        }
        if (roles.isRoleHeld(RoleManager.ROLE_CALL_SCREENING)) return "ya_concedido"
        actividad.startActivity(roles.createRequestRoleIntent(RoleManager.ROLE_CALL_SCREENING))
        return "dialogo_abierto"
    }

    private fun responder(clave: String, texto: String) {
        if (texto.isBlank()) throw ErrorAura("VACIO", "La respuesta está vacía.")
        val servicio = AuraNotificationListener.instancia
            ?: throw ErrorAura("SERVICIO_NO_CONECTADO", "Android no ha conectado el acceso a notificaciones.")
        servicio.responder(clave, texto)
    }

    private fun musica(accion: String): Map<String, Any?> {
        val gestor = contexto.getSystemService(Context.MEDIA_SESSION_SERVICE) as MediaSessionManager
        val componente = ComponentName(contexto, AuraNotificationListener::class.java)
        val sesiones: List<MediaController> = try {
            gestor.getActiveSessions(componente)
        } catch (e: SecurityException) {
            throw ErrorAura("SIN_ACCESO", "Para controlar la música necesito el acceso a notificaciones.")
        }
        if (sesiones.isEmpty()) {
            throw ErrorAura("SIN_SESION", "Ninguna aplicación está publicando una sesión de música ahora.")
        }
        val control = sesiones.first()
        val meta = control.metadata
        when (accion) {
            "pausa" -> control.transportControls.pause()
            "reproducir" -> control.transportControls.play()
            "siguiente" -> control.transportControls.skipToNext()
            "anterior" -> control.transportControls.skipToPrevious()
            "estado" -> {}
            else -> throw ErrorAura("ACCION", "No conozco la acción «$accion».")
        }
        return mapOf(
            "app" to control.packageName,
            "titulo" to meta?.getString(android.media.MediaMetadata.METADATA_KEY_TITLE),
            "artista" to meta?.getString(android.media.MediaMetadata.METADATA_KEY_ARTIST),
            "accion" to accion,
            "reproduciendo" to (control.playbackState?.state == android.media.session.PlaybackState.STATE_PLAYING),
        )
    }

    private fun mapDeEscucha(): Map<String, Any> = mapOf(
        "activa" to AuraEscuchaService.activa,
        "superposicion" to Settings.canDrawOverlays(contexto),
    )

    private fun abrirAsistente(): String {
        val intentos = listOf(
            Intent("android.settings.VOICE_INPUT_SETTINGS"),
            Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS),
        )
        for (intent in intentos) {
            try {
                actividad.startActivity(intent)
                return intent.action ?: "ajustes"
            } catch (_: Exception) {
            }
        }
        actividad.startActivity(Intent(Settings.ACTION_SETTINGS))
        return "general"
    }

    private fun esAsistente(): Boolean {
        val actual = Settings.Secure.getString(contexto.contentResolver, "assistant") ?: return false
        return actual.contains(contexto.packageName)
    }

    private fun pedirEscuchar(): Boolean {
        val pedido = actividad.intent?.getBooleanExtra(AuraEscuchaService.EXTRA_ESCUCHAR, false) == true
        if (pedido) actividad.intent?.removeExtra(AuraEscuchaService.EXTRA_ESCUCHAR)
        return pedido
    }

    private fun compartidoPendiente(): Map<String, String>? {
        val intent = actividad.intent ?: return null
        if (intent.action != Intent.ACTION_SEND) return null
        val texto = intent.getStringExtra(Intent.EXTRA_TEXT) ?: ""
        val uri = if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(Intent.EXTRA_STREAM)
        }
        val ruta = if (uri != null) copiar(uri) else ""
        intent.action = Intent.ACTION_MAIN
        if (texto.isEmpty() && ruta.isEmpty()) return null
        return mapOf("texto" to texto, "ruta" to ruta)
    }

    private fun copiar(uri: Uri): String {
        val nombre = "compartido-${System.currentTimeMillis()}"
        val destino = File(contexto.filesDir, nombre)
        contexto.contentResolver.openInputStream(uri)?.use { entrada ->
            destino.outputStream().use { salida -> entrada.copyTo(salida) }
        } ?: throw ErrorAura("ARCHIVO", "No pude leer el archivo compartido.")
        return destino.absolutePath
    }

    private fun pedirPermiso(permiso: String, result: MethodChannel.Result) {
        val nombre = when (permiso) {
            "registro_llamadas" -> Manifest.permission.READ_CALL_LOG
            "microfono" -> Manifest.permission.RECORD_AUDIO
            "sms" -> Manifest.permission.READ_SMS
            "contactos_escribir" -> Manifest.permission.WRITE_CONTACTS
            "colgar" -> Manifest.permission.ANSWER_PHONE_CALLS
            "bluetooth" -> Manifest.permission.BLUETOOTH_CONNECT
            else -> throw ErrorAura("PERMISO", "Permiso no reconocido.")
        }
        if (actividad.checkSelfPermission(nombre) == PackageManager.PERMISSION_GRANTED) {
            result.success(true)
            return
        }
        permisoPendiente?.success(false)
        permisoPendiente = result
        actividad.requestPermissions(arrayOf(nombre), CODIGO_PERMISO)
    }

    companion object {
        const val CODIGO_PERMISO = 4102
        var permisoPendiente: MethodChannel.Result? = null
    }
}
