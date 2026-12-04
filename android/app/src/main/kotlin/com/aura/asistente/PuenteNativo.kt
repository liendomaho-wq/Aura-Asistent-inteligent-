package com.aura.asistente

import android.Manifest
import android.accessibilityservice.AccessibilityService
import android.app.Activity
import android.app.ActivityManager
import android.app.AlarmManager
import android.app.AppOpsManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.admin.DevicePolicyManager
import android.app.usage.UsageStatsManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.util.Base64
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.os.StatFs
import android.provider.AlarmClock
import android.provider.CalendarContract
import android.provider.ContactsContract
import android.provider.Settings
import android.telephony.SmsManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import java.util.TimeZone

/**
 * Puente entre Flutter y las APIs públicas de Android que no tienen un plugin
 * fiable. Cada método devuelve datos reales o un error explícito; nunca simula éxito.
 */
class PuenteNativo(private val actividad: Activity) : MethodChannel.MethodCallHandler {

    private val contexto: Context = actividad.applicationContext
    private val principal = Handler(Looper.getMainLooper())
    private var receptorSms: BroadcastReceiver? = null
    private var pistaVoz: AudioTrack? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "bateria" -> result.success(bateria())
                "almacenamiento" -> result.success(almacenamiento())
                "memoria" -> result.success(memoria())
                "linterna" -> result.success(linterna(call.argument<Boolean>("encender") ?: true))
                "volumen" -> result.success(volumen())
                "fijarVolumen" -> result.success(
                    fijarVolumen(
                        call.argument<String>("flujo") ?: "media",
                        call.argument<Int>("porcentaje") ?: 50,
                    )
                )
                "brillo" -> result.success(brillo(call.argument<Int>("porcentaje") ?: 50))
                "listarApps" -> result.success(listarApps())
                "abrirApp" -> result.success(abrirApp(call.argument<String>("paquete") ?: ""))
                "abrirAjuste" -> result.success(abrirAjuste(call.argument<String>("ajuste") ?: "general"))
                "estadoEspeciales" -> result.success(estadoEspeciales())
                "notificacionesActivas" -> notificacionesActivas(result)
                "noMolestar" -> result.success(noMolestar(call.argument<Boolean>("activar") ?: true))
                "accionGlobal" -> result.success(accionGlobal(call.argument<String>("accion") ?: ""))
                "alarma" -> result.success(
                    alarma(
                        call.argument<Int>("hora") ?: 7,
                        call.argument<Int>("minuto") ?: 0,
                        call.argument<String>("etiqueta") ?: "Aura",
                    )
                )
                "temporizador" -> result.success(
                    temporizador(
                        call.argument<Int>("segundos") ?: 60,
                        call.argument<String>("etiqueta") ?: "Aura",
                    )
                )
                "eventos" -> result.success(
                    eventos(
                        (call.argument<Number>("desde") ?: 0).toLong(),
                        (call.argument<Number>("hasta") ?: 0).toLong(),
                    )
                )
                "crearEvento" -> result.success(
                    crearEvento(
                        call.argument<String>("titulo") ?: "Evento",
                        (call.argument<Number>("inicio") ?: 0).toLong(),
                        (call.argument<Number>("fin") ?: 0).toLong(),
                        call.argument<String>("descripcion"),
                    )
                )
                "buscarContactos" -> result.success(buscarContactos(call.argument<String>("consulta") ?: ""))
                "llamar" -> result.success(llamar(call.argument<String>("numero") ?: ""))
                "enviarSms" -> enviarSms(
                    call.argument<String>("numero") ?: "",
                    call.argument<String>("mensaje") ?: "",
                    result,
                )
                "usoHoy" -> result.success(usoHoy())
                "reproducirPcm" -> result.success(
                    reproducirPcm(
                        call.argument<String>("base64") ?: "",
                        call.argument<Int>("frecuencia") ?: 24000,
                    )
                )
                else -> when {
                    PuenteFase2(actividad).manejar(call, result) -> {}
                    PuenteFase3(actividad).manejar(call, result) -> {}
                    PuenteFase4(actividad).manejar(call, result) -> {}
                    PuenteV15(actividad).manejar(call, result) -> {}
                    else -> result.notImplemented()
                }
            }
        } catch (e: SecurityException) {
            result.error("SIN_PERMISO", e.message ?: "Permiso denegado por Android", null)
        } catch (e: ErrorAura) {
            result.error(e.codigo, e.message, null)
        } catch (e: Exception) {
            result.error("ERROR", e.message ?: e.javaClass.simpleName, null)
        }
    }

    fun liberar() {
        pistaVoz?.release()
        pistaVoz = null
        receptorSms?.let {
            try {
                contexto.unregisterReceiver(it)
            } catch (_: Exception) {
            }
        }
        receptorSms = null
    }

    private fun ciclosDeCarga(intent: Intent): Int? {
        if (Build.VERSION.SDK_INT < 34) return null
        val ciclos = intent.getIntExtra(BatteryManager.EXTRA_CYCLE_COUNT, -1)
        return if (ciclos >= 0) ciclos else null
    }

    // ---------------------------------------------------------------- Batería

    private fun bateria(): Map<String, Any?> {
        val intent = contexto.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            ?: throw ErrorAura("SIN_DATOS", "Android no entregó el estado de la batería")
        val nivel = intent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1)
        val escala = intent.getIntExtra(BatteryManager.EXTRA_SCALE, 100)
        val estado = intent.getIntExtra(BatteryManager.EXTRA_STATUS, -1)
        val enchufe = intent.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0)
        val temperatura = intent.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
        val voltaje = intent.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1)
        val salud = intent.getIntExtra(BatteryManager.EXTRA_HEALTH, BatteryManager.BATTERY_HEALTH_UNKNOWN)
        val porcentaje = if (nivel >= 0 && escala > 0) (nivel * 100 / escala) else -1
        return mapOf(
            "nivel" to porcentaje,
            "cargando" to (estado == BatteryManager.BATTERY_STATUS_CHARGING || estado == BatteryManager.BATTERY_STATUS_FULL),
            "llena" to (estado == BatteryManager.BATTERY_STATUS_FULL),
            "fuente" to when (enchufe) {
                BatteryManager.BATTERY_PLUGGED_AC -> "cargador"
                BatteryManager.BATTERY_PLUGGED_USB -> "usb"
                BatteryManager.BATTERY_PLUGGED_WIRELESS -> "inalambrica"
                else -> "ninguna"
            },
            // EXTRA_TEMPERATURE viene en décimas de grado Celsius.
            "temperatura" to if (temperatura == Int.MIN_VALUE) null else temperatura / 10.0,
            "voltaje" to if (voltaje > 0) voltaje else null,
            "ciclos" to ciclosDeCarga(intent),
            "salud" to when (salud) {
                BatteryManager.BATTERY_HEALTH_GOOD -> "buena"
                BatteryManager.BATTERY_HEALTH_OVERHEAT -> "sobrecalentada"
                BatteryManager.BATTERY_HEALTH_DEAD -> "agotada"
                BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE -> "sobrevoltaje"
                BatteryManager.BATTERY_HEALTH_COLD -> "fria"
                BatteryManager.BATTERY_HEALTH_UNSPECIFIED_FAILURE -> "falla"
                else -> "desconocida"
            },
        )
    }

    // ------------------------------------------------- Almacenamiento y memoria

    private fun almacenamiento(): Map<String, Any> {
        val stat = StatFs(Environment.getDataDirectory().path)
        return mapOf("total" to stat.totalBytes, "libre" to stat.availableBytes)
    }

    private fun memoria(): Map<String, Any> {
        val am = contexto.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val info = ActivityManager.MemoryInfo()
        am.getMemoryInfo(info)
        return mapOf(
            "total" to info.totalMem,
            "disponible" to info.availMem,
            "bajaMemoria" to info.lowMemory,
        )
    }

    // ------------------------------------------------------- Control del equipo

    private fun linterna(encender: Boolean): Boolean {
        val cm = contexto.getSystemService(Context.CAMERA_SERVICE) as CameraManager
        val id = cm.cameraIdList.firstOrNull { camId ->
            cm.getCameraCharacteristics(camId).get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
        } ?: throw ErrorAura("SIN_FLASH", "Este teléfono no expone un flash utilizable")
        cm.setTorchMode(id, encender)
        return encender
    }

    private fun flujoDe(nombre: String): Int = when (nombre) {
        "timbre" -> AudioManager.STREAM_RING
        "alarma" -> AudioManager.STREAM_ALARM
        "notificacion" -> AudioManager.STREAM_NOTIFICATION
        else -> AudioManager.STREAM_MUSIC
    }

    private fun volumen(): Map<String, Any> {
        val am = contexto.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        fun porcentaje(flujo: Int): Int {
            val max = am.getStreamMaxVolume(flujo)
            return if (max > 0) am.getStreamVolume(flujo) * 100 / max else 0
        }
        return mapOf(
            "media" to porcentaje(AudioManager.STREAM_MUSIC),
            "timbre" to porcentaje(AudioManager.STREAM_RING),
            "alarma" to porcentaje(AudioManager.STREAM_ALARM),
        )
    }

    private fun fijarVolumen(nombre: String, porcentaje: Int): Int {
        val am = contexto.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val flujo = flujoDe(nombre)
        val max = am.getStreamMaxVolume(flujo)
        val indice = (porcentaje.coerceIn(0, 100) * max + 50) / 100
        am.setStreamVolume(flujo, indice, AudioManager.FLAG_SHOW_UI)
        return if (max > 0) am.getStreamVolume(flujo) * 100 / max else 0
    }

    /**
     * Cambia el brillo. Con WRITE_SETTINGS concedido ajusta el brillo del sistema;
     * sin él solo puede ajustar el de la ventana de Aura, y lo informa.
     */
    private fun brillo(porcentaje: Int): Map<String, Any> {
        val valor = porcentaje.coerceIn(1, 100)
        val puedeSistema = Settings.System.canWrite(contexto)
        if (puedeSistema) {
            Settings.System.putInt(
                contexto.contentResolver,
                Settings.System.SCREEN_BRIGHTNESS_MODE,
                Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL,
            )
            Settings.System.putInt(
                contexto.contentResolver,
                Settings.System.SCREEN_BRIGHTNESS,
                (valor * 255 / 100).coerceIn(1, 255),
            )
        }
        val atributos = actividad.window.attributes
        atributos.screenBrightness = valor / 100f
        actividad.window.attributes = atributos
        return mapOf("sistema" to puedeSistema, "porcentaje" to valor)
    }

    private fun listarApps(): List<Map<String, String>> {
        val pm = contexto.packageManager
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        @Suppress("DEPRECATION")
        val actividades = pm.queryIntentActivities(intent, 0)
        return actividades
            .map {
                mapOf(
                    "nombre" to it.loadLabel(pm).toString(),
                    "paquete" to it.activityInfo.packageName,
                )
            }
            .distinctBy { it["paquete"] }
            .sortedBy { it["nombre"]?.lowercase() }
    }

    private fun abrirApp(paquete: String): Boolean {
        val intent = contexto.packageManager.getLaunchIntentForPackage(paquete) ?: return false
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        actividad.startActivity(intent)
        return true
    }

    private fun conPaquete(accion: String): Intent =
        Intent(accion, Uri.parse("package:${contexto.packageName}"))

    /** Abre el ajuste exacto pedido. Devuelve el nombre del ajuste que realmente se abrió. */
    private fun abrirAjuste(ajuste: String): String {
        val componenteNotif = ComponentName(contexto, AuraNotificationListener::class.java)
        val componenteAcc = ComponentName(contexto, AuraAccessibilityService::class.java)
        val intent: Intent = when (ajuste) {
            "wifi" -> if (Build.VERSION.SDK_INT >= 29) Intent(Settings.Panel.ACTION_WIFI) else Intent(Settings.ACTION_WIFI_SETTINGS)
            "internet" -> if (Build.VERSION.SDK_INT >= 29) Intent(Settings.Panel.ACTION_INTERNET_CONNECTIVITY) else Intent(Settings.ACTION_WIRELESS_SETTINGS)
            "panel_volumen" -> if (Build.VERSION.SDK_INT >= 29) Intent(Settings.Panel.ACTION_VOLUME) else Intent(Settings.ACTION_SOUND_SETTINGS)
            "bluetooth" -> Intent(Settings.ACTION_BLUETOOTH_SETTINGS)
            "ubicacion" -> Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)
            "pantalla" -> Intent(Settings.ACTION_DISPLAY_SETTINGS)
            "sonido" -> Intent(Settings.ACTION_SOUND_SETTINGS)
            "bateria" -> Intent(Intent.ACTION_POWER_USAGE_SUMMARY)
            "ahorro_bateria" -> Intent(Settings.ACTION_BATTERY_SAVER_SETTINGS)
            "almacenamiento" -> Intent(Settings.ACTION_INTERNAL_STORAGE_SETTINGS)
            "aplicaciones" -> Intent(Settings.ACTION_APPLICATION_SETTINGS)
            "datos" -> Intent(Settings.ACTION_DATA_ROAMING_SETTINGS)
            "modo_avion" -> Intent(Settings.ACTION_AIRPLANE_MODE_SETTINGS)
            "fecha_hora" -> Intent(Settings.ACTION_DATE_SETTINGS)
            "seguridad" -> Intent(Settings.ACTION_SECURITY_SETTINGS)
            "vpn" -> Intent(Settings.ACTION_VPN_SETTINGS)
            "opciones_desarrollador" -> Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)
            "inalambrico" -> Intent(Settings.ACTION_WIRELESS_SETTINGS)
            "idioma" -> Intent(Settings.ACTION_LOCALE_SETTINGS)
            "notificaciones" -> Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, contexto.packageName)
            "info_app" -> conPaquete(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
            "accesibilidad" -> if (Build.VERSION.SDK_INT >= 33) {
                Intent("android.settings.ACCESSIBILITY_DETAILS_SETTINGS")
                    .putExtra(Intent.EXTRA_COMPONENT_NAME, componenteAcc.flattenToString())
            } else {
                Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
            }
            "acceso_notificaciones" -> if (Build.VERSION.SDK_INT >= 30) {
                Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS)
                    .putExtra(Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME, componenteNotif.flattenToString())
            } else {
                Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS")
            }
            "superposicion" -> conPaquete(Settings.ACTION_MANAGE_OVERLAY_PERMISSION)
            "acceso_uso" -> Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
            "alarmas_exactas" -> if (Build.VERSION.SDK_INT >= 31) {
                conPaquete(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM)
            } else {
                conPaquete(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
            }
            "no_molestar" -> Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
            "escribir_ajustes" -> conPaquete(Settings.ACTION_MANAGE_WRITE_SETTINGS)
            "administrador" -> Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN)
                .putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, ComponentName(contexto, AuraDeviceAdminReceiver::class.java))
                .putExtra(
                    DevicePolicyManager.EXTRA_ADD_EXPLANATION,
                    "Aura usa este permiso solo para bloquear la pantalla cuando usted lo pida.",
                )
            else -> Intent(Settings.ACTION_SETTINGS)
        }
        return try {
            actividad.startActivity(intent)
            ajuste
        } catch (e: Exception) {
            // Algunos fabricantes no implementan el ajuste exacto: se abre la ficha de la app o Ajustes.
            try {
                actividad.startActivity(conPaquete(Settings.ACTION_APPLICATION_DETAILS_SETTINGS))
                "info_app"
            } catch (e2: Exception) {
                actividad.startActivity(Intent(Settings.ACTION_SETTINGS))
                "general"
            }
        }
    }

    // ------------------------------------------------------ Permisos especiales

    private fun servicioHabilitado(clave: String, componente: ComponentName): Boolean {
        val valor = Settings.Secure.getString(contexto.contentResolver, clave) ?: return false
        val completo = componente.flattenToString()
        val corto = componente.flattenToShortString()
        return valor.split(':').any { it.equals(completo, true) || it.equals(corto, true) }
    }

    private fun estadoEspeciales(): Map<String, Boolean> {
        val appOps = contexto.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val modoUso = if (Build.VERSION.SDK_INT >= 29) {
            appOps.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), contexto.packageName)
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), contexto.packageName)
        }
        val alarmas = if (Build.VERSION.SDK_INT >= 31) {
            (contexto.getSystemService(Context.ALARM_SERVICE) as AlarmManager).canScheduleExactAlarms()
        } else {
            true
        }
        val nm = contexto.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val dpm = contexto.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
        return mapOf(
            "accesibilidad" to servicioHabilitado(
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
                ComponentName(contexto, AuraAccessibilityService::class.java),
            ),
            "acceso_notificaciones" to servicioHabilitado(
                "enabled_notification_listeners",
                ComponentName(contexto, AuraNotificationListener::class.java),
            ),
            "superposicion" to Settings.canDrawOverlays(contexto),
            "acceso_uso" to (modoUso == AppOpsManager.MODE_ALLOWED),
            "alarmas_exactas" to alarmas,
            "no_molestar" to nm.isNotificationPolicyAccessGranted,
            "escribir_ajustes" to Settings.System.canWrite(contexto),
            "administrador" to dpm.isAdminActive(ComponentName(contexto, AuraDeviceAdminReceiver::class.java)),
        )
    }

    // ----------------------------------------------------------- Notificaciones

    private fun notificacionesActivas(result: MethodChannel.Result) {
        val habilitado = servicioHabilitado(
            "enabled_notification_listeners",
            ComponentName(contexto, AuraNotificationListener::class.java),
        )
        if (!habilitado) {
            result.error("SIN_ACCESO", "El acceso a notificaciones no está concedido", null)
            return
        }
        val servicio = AuraNotificationListener.instancia
        if (servicio == null) {
            result.error(
                "SERVICIO_NO_CONECTADO",
                "El acceso está concedido, pero Android aún no conectó el servicio. Desactívelo y actívelo de nuevo.",
                null,
            )
            return
        }
        result.success(servicio.notificacionesActivas())
    }

    private fun noMolestar(activar: Boolean): Boolean {
        val nm = contexto.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!nm.isNotificationPolicyAccessGranted) {
            throw ErrorAura("SIN_ACCESO", "Falta el permiso de acceso a No molestar")
        }
        nm.setInterruptionFilter(
            if (activar) NotificationManager.INTERRUPTION_FILTER_PRIORITY else NotificationManager.INTERRUPTION_FILTER_ALL
        )
        return activar
    }

    /** Acciones globales: requieren el servicio de accesibilidad (o administrador para bloquear). */
    private fun accionGlobal(accion: String): String {
        val servicio = AuraAccessibilityService.instancia
        if (accion == "bloquear") {
            if (servicio != null && Build.VERSION.SDK_INT >= 28) {
                if (servicio.ejecutar(AccessibilityService.GLOBAL_ACTION_LOCK_SCREEN)) return "accesibilidad"
            }
            val dpm = contexto.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
            val admin = ComponentName(contexto, AuraDeviceAdminReceiver::class.java)
            if (dpm.isAdminActive(admin)) {
                dpm.lockNow()
                return "administrador"
            }
            throw ErrorAura("SIN_ACCESO", "Para bloquear la pantalla active Accesibilidad o Administrador de dispositivo")
        }
        if (servicio == null) {
            throw ErrorAura("SIN_ACCESO", "El servicio de accesibilidad de Aura no está activo")
        }
        val codigo = when (accion) {
            "notificaciones" -> AccessibilityService.GLOBAL_ACTION_NOTIFICATIONS
            "ajustes_rapidos" -> AccessibilityService.GLOBAL_ACTION_QUICK_SETTINGS
            "recientes" -> AccessibilityService.GLOBAL_ACTION_RECENTS
            "inicio" -> AccessibilityService.GLOBAL_ACTION_HOME
            "atras" -> AccessibilityService.GLOBAL_ACTION_BACK
            "captura" -> if (Build.VERSION.SDK_INT >= 28) AccessibilityService.GLOBAL_ACTION_TAKE_SCREENSHOT
            else throw ErrorAura("NO_SOPORTADO", "La captura requiere Android 9 o superior")
            else -> throw ErrorAura("NO_SOPORTADO", "Acción desconocida: $accion")
        }
        if (!servicio.ejecutar(codigo)) throw ErrorAura("FALLO", "Android rechazó la acción")
        return "accesibilidad"
    }

    // ----------------------------------------------------- Alarmas del sistema

    private fun alarma(hora: Int, minuto: Int, etiqueta: String): Boolean {
        val intent = Intent(AlarmClock.ACTION_SET_ALARM)
            .putExtra(AlarmClock.EXTRA_HOUR, hora)
            .putExtra(AlarmClock.EXTRA_MINUTES, minuto)
            .putExtra(AlarmClock.EXTRA_MESSAGE, etiqueta)
            .putExtra(AlarmClock.EXTRA_SKIP_UI, true)
        if (intent.resolveActivity(contexto.packageManager) == null) {
            throw ErrorAura("SIN_APP_RELOJ", "No hay una app de reloj que acepte alarmas")
        }
        actividad.startActivity(intent)
        return true
    }

    private fun temporizador(segundos: Int, etiqueta: String): Boolean {
        val intent = Intent(AlarmClock.ACTION_SET_TIMER)
            .putExtra(AlarmClock.EXTRA_LENGTH, segundos)
            .putExtra(AlarmClock.EXTRA_MESSAGE, etiqueta)
            .putExtra(AlarmClock.EXTRA_SKIP_UI, true)
        if (intent.resolveActivity(contexto.packageManager) == null) {
            throw ErrorAura("SIN_APP_RELOJ", "No hay una app de reloj que acepte temporizadores")
        }
        actividad.startActivity(intent)
        return true
    }

    // ---------------------------------------------------------------- Calendario

    private fun eventos(desde: Long, hasta: Long): List<Map<String, Any?>> {
        exigirPermiso(Manifest.permission.READ_CALENDAR)
        val constructor = CalendarContract.Instances.CONTENT_URI.buildUpon()
        ContentUris.appendId(constructor, desde)
        ContentUris.appendId(constructor, hasta)
        val proyeccion = arrayOf(
            CalendarContract.Instances.EVENT_ID,
            CalendarContract.Instances.TITLE,
            CalendarContract.Instances.BEGIN,
            CalendarContract.Instances.END,
            CalendarContract.Instances.ALL_DAY,
            CalendarContract.Instances.CALENDAR_DISPLAY_NAME,
            CalendarContract.Instances.EVENT_LOCATION,
        )
        val lista = mutableListOf<Map<String, Any?>>()
        contexto.contentResolver.query(
            constructor.build(), proyeccion, null, null,
            "${CalendarContract.Instances.BEGIN} ASC",
        )?.use { c ->
            while (c.moveToNext() && lista.size < 100) {
                lista.add(
                    mapOf(
                        "id" to c.getLong(0),
                        "titulo" to (c.getString(1) ?: "(Sin título)"),
                        "inicio" to c.getLong(2),
                        "fin" to c.getLong(3),
                        "todoElDia" to (c.getInt(4) == 1),
                        "calendario" to c.getString(5),
                        "lugar" to c.getString(6),
                    )
                )
            }
        }
        return lista
    }

    private fun crearEvento(titulo: String, inicio: Long, fin: Long, descripcion: String?): Map<String, Any> {
        exigirPermiso(Manifest.permission.WRITE_CALENDAR)
        exigirPermiso(Manifest.permission.READ_CALENDAR)
        val proyeccion = arrayOf(
            CalendarContract.Calendars._ID,
            CalendarContract.Calendars.CALENDAR_DISPLAY_NAME,
            CalendarContract.Calendars.IS_PRIMARY,
        )
        val seleccion = "${CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL} >= ? AND ${CalendarContract.Calendars.VISIBLE} = 1"
        var idCalendario = -1L
        var nombreCalendario = ""
        contexto.contentResolver.query(
            CalendarContract.Calendars.CONTENT_URI, proyeccion, seleccion,
            arrayOf(CalendarContract.Calendars.CAL_ACCESS_CONTRIBUTOR.toString()),
            "${CalendarContract.Calendars.IS_PRIMARY} DESC",
        )?.use { c ->
            if (c.moveToFirst()) {
                idCalendario = c.getLong(0)
                nombreCalendario = c.getString(1) ?: ""
            }
        }
        if (idCalendario < 0) {
            throw ErrorAura("SIN_CALENDARIO", "No hay un calendario con permiso de escritura en el teléfono")
        }
        val valores = ContentValues().apply {
            put(CalendarContract.Events.CALENDAR_ID, idCalendario)
            put(CalendarContract.Events.TITLE, titulo)
            put(CalendarContract.Events.DTSTART, inicio)
            put(CalendarContract.Events.DTEND, fin)
            put(CalendarContract.Events.EVENT_TIMEZONE, TimeZone.getDefault().id)
            if (descripcion != null) put(CalendarContract.Events.DESCRIPTION, descripcion)
        }
        val uri = contexto.contentResolver.insert(CalendarContract.Events.CONTENT_URI, valores)
            ?: throw ErrorAura("FALLO", "Android no guardó el evento")
        return mapOf("id" to ContentUris.parseId(uri), "calendario" to nombreCalendario)
    }

    // ------------------------------------------------------ Contactos, llamadas, SMS

    private fun buscarContactos(consulta: String): List<Map<String, Any?>> {
        exigirPermiso(Manifest.permission.READ_CONTACTS)
        if (consulta.isBlank()) return emptyList()
        val uri = Uri.withAppendedPath(
            ContactsContract.CommonDataKinds.Phone.CONTENT_FILTER_URI,
            Uri.encode(consulta),
        )
        val proyeccion = arrayOf(
            ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
            ContactsContract.CommonDataKinds.Phone.NUMBER,
            ContactsContract.CommonDataKinds.Phone.TYPE,
        )
        val lista = mutableListOf<Map<String, Any?>>()
        val vistos = mutableSetOf<String>()
        contexto.contentResolver.query(uri, proyeccion, null, null, null)?.use { c ->
            while (c.moveToNext() && lista.size < 10) {
                val numero = c.getString(1) ?: continue
                val clave = numero.filter { it.isDigit() || it == '+' }
                if (!vistos.add(clave)) continue
                lista.add(
                    mapOf(
                        "nombre" to c.getString(0),
                        "numero" to numero,
                        "tipo" to when (c.getInt(2)) {
                            ContactsContract.CommonDataKinds.Phone.TYPE_MOBILE -> "móvil"
                            ContactsContract.CommonDataKinds.Phone.TYPE_HOME -> "casa"
                            ContactsContract.CommonDataKinds.Phone.TYPE_WORK -> "trabajo"
                            else -> "otro"
                        },
                    )
                )
            }
        }
        return lista
    }

    private fun llamar(numero: String): Boolean {
        exigirPermiso(Manifest.permission.CALL_PHONE)
        if (numero.isBlank()) throw ErrorAura("NUMERO_VACIO", "No hay número")
        val intent = Intent(Intent.ACTION_CALL, Uri.parse("tel:${Uri.encode(numero)}"))
        actividad.startActivity(intent)
        return true
    }

    /**
     * Envía un SMS y responde solo cuando Android confirma que salió (o falló),
     * gracias al PendingIntent de "enviado". Nunca da por hecho el envío.
     */
    private fun enviarSms(numero: String, mensaje: String, result: MethodChannel.Result) {
        exigirPermiso(Manifest.permission.SEND_SMS)
        if (numero.isBlank() || mensaje.isBlank()) {
            result.error("DATOS_VACIOS", "Falta número o mensaje", null)
            return
        }
        val accion = "com.aura.asistente.SMS_ENVIADO"
        var respondido = false
        fun responder(ok: Boolean, detalle: String) {
            if (respondido) return
            respondido = true
            liberar()
            if (ok) result.success(true) else result.error("SMS_FALLO", detalle, null)
        }
        val receptor = object : BroadcastReceiver() {
            override fun onReceive(ctx: Context?, intent: Intent?) {
                when (resultCode) {
                    Activity.RESULT_OK -> responder(true, "")
                    SmsManager.RESULT_ERROR_NO_SERVICE -> responder(false, "Sin servicio de red móvil")
                    SmsManager.RESULT_ERROR_RADIO_OFF -> responder(false, "La radio está apagada (modo avión)")
                    else -> responder(false, "La operadora rechazó el SMS (código $resultCode)")
                }
            }
        }
        liberar()
        receptorSms = receptor
        val filtro = IntentFilter(accion)
        if (Build.VERSION.SDK_INT >= 33) {
            contexto.registerReceiver(receptor, filtro, Context.RECEIVER_NOT_EXPORTED)
        } else {
            contexto.registerReceiver(receptor, filtro)
        }
        val enviado = PendingIntent.getBroadcast(
            contexto, 0, Intent(accion).setPackage(contexto.packageName),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val sms: SmsManager = if (Build.VERSION.SDK_INT >= 31) {
            contexto.getSystemService(SmsManager::class.java)
        } else {
            @Suppress("DEPRECATION")
            SmsManager.getDefault()
        }
        val partes = sms.divideMessage(mensaje)
        val intentos = ArrayList<PendingIntent?>(partes.size)
        for (i in partes.indices) intentos.add(if (i == partes.size - 1) enviado else null)
        sms.sendMultipartTextMessage(numero, null, partes, intentos, null)
        principal.postDelayed({ responder(false, "Android no confirmó el envío en 45 segundos") }, 45_000)
    }

    // ------------------------------------------------------------ Uso de apps

    private fun usoHoy(): List<Map<String, Any>> {
        val usm = contexto.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val inicio = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        val datos = usm.queryAndAggregateUsageStats(inicio, System.currentTimeMillis())
        if (datos.isEmpty()) throw ErrorAura("SIN_ACCESO", "Sin acceso de uso o sin datos hoy")
        val pm = contexto.packageManager
        return datos.values
            .filter { it.totalTimeInForeground > 60_000 && it.packageName != contexto.packageName }
            .sortedByDescending { it.totalTimeInForeground }
            .take(5)
            .map {
                val nombre = try {
                    pm.getApplicationLabel(pm.getApplicationInfo(it.packageName, 0)).toString()
                } catch (e: Exception) {
                    it.packageName
                }
                mapOf("nombre" to nombre, "minutos" to (it.totalTimeInForeground / 60_000).toInt())
            }
    }

    /** Reproduce PCM 16-bit mono (lo que devuelve Gemini TTS). Falla si el audio no es válido. */
    private fun reproducirPcm(base64: String, frecuencia: Int): Boolean {
        if (base64.isBlank()) throw ErrorAura("AUDIO_VACIO", "No llegó audio para reproducir")
        val datos = Base64.decode(base64, Base64.DEFAULT)
        if (datos.size < 2) throw ErrorAura("AUDIO_VACIO", "El audio recibido está vacío")
        val hz = frecuencia.coerceIn(8000, 48000)
        val minimo = AudioTrack.getMinBufferSize(hz, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT)
        val pista = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build(),
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(hz)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build(),
            )
            .setTransferMode(AudioTrack.MODE_STATIC)
            .setBufferSizeInBytes(maxOf(minimo, datos.size))
            .build()
        val escritos = pista.write(datos, 0, datos.size)
        if (escritos <= 0) {
            pista.release()
            throw ErrorAura("AUDIO_FALLO", "Android no pudo reproducir el audio")
        }
        pistaVoz?.release()
        pistaVoz = pista
        pista.play()
        return true
    }

    private fun exigirPermiso(permiso: String) {
        if (contexto.checkSelfPermission(permiso) != PackageManager.PERMISSION_GRANTED) {
            throw ErrorAura("SIN_PERMISO", "Falta el permiso $permiso")
        }
    }
}

/** Error con código que Flutter puede interpretar para mostrar la guía correcta. */
class ErrorAura(val codigo: String, mensaje: String) : Exception(mensaje)
