package com.aura.asistente

import android.Manifest
import android.app.Activity
import android.app.WallpaperManager
import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.net.Uri
import android.net.wifi.WifiManager
import android.nfc.NdefMessage
import android.nfc.NdefRecord
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.tech.Ndef
import android.os.Build
import android.os.StatFs
import android.provider.ContactsContract
import android.provider.Settings
import android.provider.Telephony
import android.telecom.TelecomManager
import android.view.WindowManager
import java.io.File
import java.io.FileOutputStream
import java.util.zip.ZipEntry
import java.util.zip.ZipOutputStream
import kotlin.math.sqrt
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Funciones de la 1.5 que salen de una API pública. Si Android no entrega el
 * dato, el mapa lo dice. No hay resultados inventados.
 */
class PuenteV15(private val actividad: Activity) {
    private val contexto: Context = actividad.applicationContext

    fun manejar(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "smsRecientes" -> result.success(smsRecientes())
            "colgarLlamada" -> result.success(colgar())
            "bluetoothEmparejados" -> result.success(bluetooth())
            "desinstalar" -> result.success(desinstalar(call.argument<String>("paquete") ?: ""))
            "fondoPantalla" -> result.success(fondo(call.argument<String>("ruta") ?: ""))
            "pantallaEncendida" -> result.success(pantalla(call.argument<Boolean>("activa") == true))
            "lecturaSensores" -> sensores(result)
            "pasos" -> pasos(result)
            "permisosPeligrosos" -> result.success(permisos())
            "administradores" -> result.success(administradores())
            "detalleAlmacen" -> result.success(almacen())
            "senalWifi" -> result.success(senalWifi())
            "redesWifi" -> result.success(redesWifi())
            "auriculares" -> result.success(auriculares())
            "sonometro" -> sonometro(result)
            "vigilarCaida" -> vigilarCaida(result)
            "nfcPreparar" -> result.success(nfcPreparar())
            "nfcUltimo" -> result.success(mapOf("texto" to ultimoTextoNfc))
            "nfcEscribir" -> result.success(nfcEscribir(call.argument<String>("texto") ?: ""))
            "comprimirPrivado" -> comprimir(result)
            "archivosGrandes" -> result.success(archivosGrandes())
            "borrarArchivoPrivado" -> result.success(borrarPrivado(call.argument<String>("ruta") ?: ""))
            "crearContacto" -> result.success(crearContacto(call.argument<String>("nombre") ?: "", call.argument<String>("telefono") ?: ""))
            "textoSeleccionado" -> result.success(textoSeleccionado())
            "vecinosArp" -> result.success(vecinos())
            "tocarTexto" -> result.success(mapOf("mensaje" to tocar(call.argument<String>("texto") ?: "")))
            "escribirCampo" -> result.success(mapOf("mensaje" to escribir(call.argument<String>("texto") ?: "")))
            "usoAjeno" -> result.success(
                mapOf(
                    "disponible" to false,
                    "motivo" to "Android no deja que una app normal sepa qué otra aplicación está usando el micrófono o la cámara.",
                ),
            )
            else -> return false
        }
        return true
    }

    private fun smsRecientes(): List<Map<String, Any?>> {
        if (actividad.checkSelfPermission(Manifest.permission.READ_SMS) != PackageManager.PERMISSION_GRANTED) {
            throw ErrorAura("SIN_PERMISO", "Falta el permiso para leer SMS. No leí la bandeja.")
        }
        val cursor = contexto.contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            arrayOf(Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE),
            null,
            null,
            "${Telephony.Sms.DATE} DESC",
        ) ?: return emptyList()
        cursor.use {
            val lista = mutableListOf<Map<String, Any?>>()
            while (it.moveToNext() && lista.size < 8) {
                lista.add(
                    mapOf(
                        "de" to it.getString(0),
                        "texto" to it.getString(1),
                        "fecha" to it.getLong(2),
                    ),
                )
            }
            return lista
        }
    }

    private fun colgar(): Map<String, Any?> {
        if (Build.VERSION.SDK_INT < 28) {
            return mapOf("hecho" to false, "motivo" to "Colgar por voz pide Android 9 o superior.")
        }
        if (actividad.checkSelfPermission(Manifest.permission.ANSWER_PHONE_CALLS) != PackageManager.PERMISSION_GRANTED) {
            throw ErrorAura("SIN_PERMISO", "Falta el permiso para gestionar llamadas. No colgué.")
        }
        val telecom = contexto.getSystemService(TelecomManager::class.java)
        val hecho = telecom.endCall()
        return mapOf(
            "hecho" to hecho,
            "motivo" to if (hecho) {
                "Android aceptó cortar la llamada."
            } else {
                "Android no dejó colgar. En muchos teléfonos solo el marcador predeterminado puede cortar la llamada."
            },
        )
    }

    private fun bluetooth(): List<Map<String, Any?>> {
        if (Build.VERSION.SDK_INT >= 31 &&
            actividad.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED
        ) {
            throw ErrorAura("SIN_PERMISO", "Falta el permiso de Bluetooth para ver los emparejados.")
        }
        val adaptador = contexto.getSystemService(BluetoothManager::class.java).adapter
            ?: throw ErrorAura("SIN_BLUETOOTH", "Este teléfono no informó un adaptador Bluetooth.")
        return adaptador.bondedDevices.map { dispositivo ->
            mapOf("nombre" to (dispositivo.name ?: "sin nombre"), "direccion" to dispositivo.address)
        }
    }

    private fun desinstalar(paquete: String): Map<String, Any?> {
        if (!paquete.contains('.')) throw ErrorAura("PAQUETE", "El paquete no parece válido. No abrí la desinstalación.")
        val intent = Intent(Intent.ACTION_DELETE, Uri.parse("package:$paquete")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        actividad.startActivity(intent)
        return mapOf("abierto" to true, "paquete" to paquete)
    }

    private fun fondo(ruta: String): Map<String, Any?> {
        val archivo = File(ruta)
        if (!archivo.exists()) throw ErrorAura("ARCHIVO", "No encontré la imagen. No cambié el fondo.")
        archivo.inputStream().use { entrada ->
            WallpaperManager.getInstance(contexto).setStream(entrada)
        }
        return mapOf("hecho" to true)
    }

    private fun pantalla(activa: Boolean): Map<String, Any?> {
        actividad.runOnUiThread {
            if (activa) {
                actividad.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            } else {
                actividad.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            }
        }
        return mapOf("activa" to activa, "alcance" to "Solo mientras Aura está abierta. No impide que el sistema duerma otras apps.")
    }

    private fun sensores(result: MethodChannel.Result) {
        val gestor = contexto.getSystemService(Context.SENSOR_SERVICE) as SensorManager
        val presion = gestor.getDefaultSensor(Sensor.TYPE_PRESSURE)
        val acel = gestor.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        val mag = gestor.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        if (presion == null && acel == null) {
            result.success(mapOf("motivo" to "Este teléfono no expuso presión ni brújula."))
            return
        }
        var p: Float? = null
        var a: FloatArray? = null
        var m: FloatArray? = null
        var respondido = false
        val oyente = object : SensorEventListener {
            override fun onSensorChanged(evento: SensorEvent) {
                when (evento.sensor.type) {
                    Sensor.TYPE_PRESSURE -> p = evento.values[0]
                    Sensor.TYPE_ACCELEROMETER -> a = evento.values.clone()
                    Sensor.TYPE_MAGNETIC_FIELD -> m = evento.values.clone()
                }
                if (!respondido && (p != null || (a != null && m != null) || (presion == null && a != null))) {
                    respondido = true
                    gestor.unregisterListener(this)
                    val orientacion = orientar(a, m)
                    val hpa = p
                    val altitud = if (hpa != null) SensorManager.getAltitude(SensorManager.PRESSURE_STANDARD_ATMOSPHERE, hpa) else null
                    actividad.runOnUiThread {
                        result.success(
                            mapOf(
                                "presionHpa" to hpa,
                                "altitudMetros" to altitud,
                                "grados" to orientacion,
                                "aviso" to "La altitud sale de la presión, no del GPS. La brújula es la lectura de este instante.",
                            ),
                        )
                    }
                }
            }
            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }
        if (presion != null) gestor.registerListener(oyente, presion, SensorManager.SENSOR_DELAY_NORMAL)
        if (acel != null) gestor.registerListener(oyente, acel, SensorManager.SENSOR_DELAY_NORMAL)
        if (mag != null) gestor.registerListener(oyente, mag, SensorManager.SENSOR_DELAY_NORMAL)
        actividad.window.decorView.postDelayed({
            if (!respondido) {
                respondido = true
                gestor.unregisterListener(oyente)
                result.success(mapOf("motivo" to "Los sensores no entregaron una lectura a tiempo."))
            }
        }, 2500)
    }

    private fun orientar(aceleracion: FloatArray?, magnetico: FloatArray?): Double? {
        if (aceleracion == null || magnetico == null) return null
        val r = FloatArray(9)
        val o = FloatArray(3)
        if (!SensorManager.getRotationMatrix(r, null, aceleracion, magnetico)) return null
        SensorManager.getOrientation(r, o)
        var grados = Math.toDegrees(o[0].toDouble())
        if (grados < 0) grados += 360
        return grados
    }

    private fun pasos(result: MethodChannel.Result) {
        val gestor = contexto.getSystemService(Context.SENSOR_SERVICE) as SensorManager
        val sensor = gestor.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        if (sensor == null) {
            result.success(mapOf("pasos" to null, "motivo" to "No hay contador de pasos. No uso Health Connect."))
            return
        }
        var respondido = false
        val oyente = object : SensorEventListener {
            override fun onSensorChanged(evento: SensorEvent) {
                if (respondido) return
                respondido = true
                gestor.unregisterListener(this)
                actividad.runOnUiThread {
                    result.success(
                        mapOf(
                            "pasos" to evento.values[0].toInt(),
                            "aviso" to "Es el contador desde el último arranque, no el día de Health Connect.",
                        ),
                    )
                }
            }
            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }
        gestor.registerListener(oyente, sensor, SensorManager.SENSOR_DELAY_NORMAL)
        actividad.window.decorView.postDelayed({
            if (!respondido) {
                respondido = true
                gestor.unregisterListener(oyente)
                result.success(mapOf("pasos" to null, "motivo" to "El contador no respondió."))
            }
        }, 2000)
    }

    private fun permisos(): List<Map<String, Any?>> {
        val peligrosos = setOf(
            Manifest.permission.CAMERA,
            Manifest.permission.RECORD_AUDIO,
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION,
            Manifest.permission.READ_SMS,
            Manifest.permission.SEND_SMS,
            Manifest.permission.READ_CONTACTS,
        )
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val apps = if (Build.VERSION.SDK_INT >= 33) {
            contexto.packageManager.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            contexto.packageManager.queryIntentActivities(intent, 0)
        }
        return apps.mapNotNull { info ->
            val paquete = info.activityInfo?.packageName ?: return@mapNotNull null
            val pedidos = try {
                contexto.packageManager.getPackageInfo(paquete, PackageManager.GET_PERMISSIONS).requestedPermissions
            } catch (_: Exception) {
                null
            } ?: return@mapNotNull null
            val tiene = pedidos.filter { peligrosos.contains(it) }
            if (tiene.isEmpty()) return@mapNotNull null
            mapOf("paquete" to paquete, "permisos" to tiene)
        }.take(40)
    }

    private fun administradores(): List<String> {
        val dpm = contexto.getSystemService(Context.DEVICE_POLICY_SERVICE) as android.app.admin.DevicePolicyManager
        return dpm.activeAdmins?.map { it.packageName } ?: emptyList()
    }

    private fun almacen(): Map<String, Any?> {
        val stat = StatFs(contexto.filesDir.absolutePath)
        val libre = stat.availableBytes
        val total = stat.totalBytes
        return mapOf(
            "bytesLibres" to libre,
            "bytesTotales" to total,
            "aviso" to "Es el almacenamiento que Android reporta para el área de datos. No desglosé fotos de otras apps: haría falta recorrer el almacenamiento compartido.",
        )
    }

    private fun senalWifi(): Map<String, Any?> {
        val wifi = contexto.getSystemService(Context.WIFI_SERVICE) as WifiManager
        val rssi = wifi.connectionInfo?.rssi ?: return mapOf("rssi" to null)
        if (rssi <= -127) return mapOf("rssi" to null, "motivo" to "Android no entregó la señal.")
        return mapOf("rssi" to rssi, "aviso" to "No muestro el nombre de la red.")
    }

    private fun redesWifi(): Map<String, Any?> {
        val wifi = contexto.getSystemService(Context.WIFI_SERVICE) as WifiManager
        val lista = try {
            wifi.scanResults
        } catch (_: SecurityException) {
            null
        }
        if (lista.isNullOrEmpty()) {
            return mapOf(
                "redes" to emptyList<String>(),
                "motivo" to "Android no entregó redes cercanas. El escaneo suele exigir ubicación precisa y el sistema lo limita. No invento la lista.",
            )
        }
        val abiertas = lista.count { it.capabilities?.contains("WEP") == false && it.capabilities?.contains("WPA") == false && it.capabilities?.contains("PSK") == false && it.capabilities?.contains("EAP") == false && it.capabilities?.contains("SAE") == false }
        return mapOf(
            "cantidad" to lista.size,
            "abiertas" to abiertas,
            "aviso" to "No muestro los nombres. Cuento las que el escaneo devolvió ahora.",
        )
    }

    private fun auriculares(): Map<String, Any?> {
        val audio = contexto.getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager
        val dispositivos = audio.getDevices(android.media.AudioManager.GET_DEVICES_OUTPUTS)
        val hay = dispositivos.any {
            it.type == android.media.AudioDeviceInfo.TYPE_WIRED_HEADSET ||
                it.type == android.media.AudioDeviceInfo.TYPE_WIRED_HEADPHONES ||
                it.type == android.media.AudioDeviceInfo.TYPE_BLUETOOTH_A2DP ||
                it.type == android.media.AudioDeviceInfo.TYPE_BLE_HEADSET
        }
        return mapOf("conectados" to hay)
    }

    private fun sonometro(result: MethodChannel.Result) {
        if (actividad.checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            result.error("SIN_PERMISO", "Falta el micrófono. No medí el ruido.", null)
            return
        }
        val buffer = AudioRecord.getMinBufferSize(44100, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
        if (buffer <= 0) {
            result.success(mapOf("db" to null, "motivo" to "El micrófono no aceptó esta medición."))
            return
        }
        val grabacion = AudioRecord(MediaRecorder.AudioSource.MIC, 44100, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, buffer)
        Thread {
            try {
                grabacion.startRecording()
                val datos = ShortArray(buffer)
                val leidos = grabacion.read(datos, 0, datos.size)
                grabacion.stop()
                grabacion.release()
                if (leidos <= 0) {
                    actividad.runOnUiThread { result.success(mapOf("db" to null, "motivo" to "No llegó audio.")) }
                    return@Thread
                }
                var suma = 0.0
                for (i in 0 until leidos) {
                    val n = datos[i] / 32768.0
                    suma += n * n
                }
                val rms = sqrt(suma / leidos)
                val db = if (rms <= 0.0) null else (20 * kotlin.math.log10(rms)).toInt()
                actividad.runOnUiThread {
                    result.success(
                        mapOf(
                            "db" to db,
                            "aviso" to "No está calibrado. No es un sonómetro de laboratorio. Es la amplitud de un instante.",
                        ),
                    )
                }
            } catch (e: Exception) {
                actividad.runOnUiThread { result.error("AUDIO", e.message ?: "No pude medir el ruido", null) }
            }
        }.start()
    }

    private fun vigilarCaida(result: MethodChannel.Result) {
        val gestor = contexto.getSystemService(Context.SENSOR_SERVICE) as SensorManager
        val sensor = gestor.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        if (sensor == null) {
            result.success(mapOf("caida" to false, "motivo" to "No hay acelerómetro."))
            return
        }
        var maximo = 0.0
        var respondido = false
        val oyente = object : SensorEventListener {
            override fun onSensorChanged(evento: SensorEvent) {
                val x = evento.values[0].toDouble()
                val y = evento.values[1].toDouble()
                val z = evento.values[2].toDouble()
                val mag = sqrt(x * x + y * y + z * z)
                if (mag > maximo) maximo = mag
            }
            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }
        gestor.registerListener(oyente, sensor, SensorManager.SENSOR_DELAY_GAME)
        actividad.window.decorView.postDelayed({
            if (respondido) return@postDelayed
            respondido = true
            gestor.unregisterListener(oyente)
            result.success(
                mapOf(
                    "caida" to (maximo >= 30),
                    "magnitud" to maximo,
                    "aviso" to "Vigilo unos segundos con Aura abierta. No es un detector médico ni sigue con la pantalla apagada.",
                ),
            )
        }, 8000)
    }

    private fun nfcPreparar(): Map<String, Any?> {
        val adaptador = NfcAdapter.getDefaultAdapter(contexto)
            ?: return mapOf("disponible" to false, "motivo" to "Este teléfono no tiene NFC.")
        if (!adaptador.isEnabled) {
            return mapOf("disponible" to true, "activo" to false, "motivo" to "El NFC está apagado. Ábralo en los ajustes.")
        }
        adaptador.enableReaderMode(actividad, { etiqueta ->
            ultimaEtiqueta = etiqueta
            ultimoTextoNfc = leerNdef(etiqueta)
        }, NfcAdapter.FLAG_READER_NFC_A or NfcAdapter.FLAG_READER_NFC_B or NfcAdapter.FLAG_READER_SKIP_NDEF_CHECK, null)
        return mapOf("disponible" to true, "activo" to true, "motivo" to "Acerque la etiqueta. Luego pida qué dice.")
    }

    private fun nfcEscribir(texto: String): Map<String, Any?> {
        val etiqueta = ultimaEtiqueta ?: throw ErrorAura("SIN_ETIQUETA", "Acerque una etiqueta y vuelva a pedirlo. No escribí nada.")
        val ndef = Ndef.get(etiqueta) ?: throw ErrorAura("SIN_NDEF", "La etiqueta no acepta NDEF. No escribí.")
        if (texto.isBlank()) throw ErrorAura("VACIO", "No hay texto para escribir.")
        ndef.connect()
        try {
            ndef.writeNdefMessage(NdefMessage(arrayOf(NdefRecord.createTextRecord("es", texto))))
        } finally {
            ndef.close()
        }
        return mapOf("hecho" to true)
    }

    private fun comprimir(result: MethodChannel.Result) {
        Thread {
            try {
                val destino = File(contexto.cacheDir, "aura-privado.zip")
                ZipOutputStream(FileOutputStream(destino)).use { zip ->
                    val raiz = contexto.filesDir
                    raiz.walkTopDown().filter { it.isFile }.forEach { archivo ->
                        val nombre = archivo.relativeTo(raiz).path
                        zip.putNextEntry(ZipEntry(nombre))
                        archivo.inputStream().use { it.copyTo(zip) }
                        zip.closeEntry()
                    }
                }
                actividad.runOnUiThread { result.success(mapOf("ruta" to destino.absolutePath, "bytes" to destino.length())) }
            } catch (e: Exception) {
                actividad.runOnUiThread { result.error("ZIP", e.message ?: "No pude comprimir", null) }
            }
        }.start()
    }

    private fun archivosGrandes(): List<Map<String, Any?>> {
        return contexto.filesDir.walkTopDown().filter { it.isFile && it.length() >= 1024 * 1024 }
            .sortedByDescending { it.length() }
            .take(15)
            .map { mapOf<String, Any?>("ruta" to it.absolutePath, "bytes" to it.length(), "nombre" to it.name) }
            .toList()
    }

    private fun borrarPrivado(ruta: String): Map<String, Any?> {
        val archivo = File(ruta)
        val raiz = contexto.filesDir.canonicalFile
        if (!archivo.canonicalFile.path.startsWith(raiz.path)) {
            throw ErrorAura("FUERA", "Ese archivo no está en la carpeta privada de Aura. No lo borré.")
        }
        val hecho = archivo.delete()
        return mapOf("hecho" to hecho)
    }

    private fun crearContacto(nombre: String, telefono: String): Map<String, Any?> {
        if (actividad.checkSelfPermission(Manifest.permission.WRITE_CONTACTS) != PackageManager.PERMISSION_GRANTED) {
            throw ErrorAura("SIN_PERMISO", "Falta el permiso para crear contactos. No guardé a nadie.")
        }
        if (nombre.isBlank() || telefono.isBlank()) throw ErrorAura("DATOS", "Hacen falta nombre y teléfono.")
        val ops = arrayListOf(
            android.content.ContentProviderOperation.newInsert(ContactsContract.RawContacts.CONTENT_URI)
                .withValue(ContactsContract.RawContacts.ACCOUNT_TYPE, null)
                .withValue(ContactsContract.RawContacts.ACCOUNT_NAME, null)
                .build(),
            android.content.ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                .withValue(ContactsContract.Data.MIMETYPE, ContactsContract.CommonDataKinds.StructuredName.CONTENT_ITEM_TYPE)
                .withValue(ContactsContract.CommonDataKinds.StructuredName.DISPLAY_NAME, nombre)
                .build(),
            android.content.ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                .withValue(ContactsContract.Data.MIMETYPE, ContactsContract.CommonDataKinds.Phone.CONTENT_ITEM_TYPE)
                .withValue(ContactsContract.CommonDataKinds.Phone.NUMBER, telefono)
                .withValue(ContactsContract.CommonDataKinds.Phone.TYPE, ContactsContract.CommonDataKinds.Phone.TYPE_MOBILE)
                .build(),
        )
        contexto.contentResolver.applyBatch(ContactsContract.AUTHORITY, ops)
        return mapOf("hecho" to true, "nombre" to nombre)
    }

    private fun textoSeleccionado(): Map<String, String>? {
        val intent = actividad.intent ?: return null
        if (intent.action != Intent.ACTION_PROCESS_TEXT) return null
        val texto = intent.getStringExtra(Intent.EXTRA_PROCESS_TEXT) ?: return null
        intent.action = Intent.ACTION_MAIN
        if (texto.isBlank()) return null
        return mapOf("texto" to texto)
    }

    private fun vecinos(): List<Map<String, String>> {
        val archivo = File("/proc/net/arp")
        if (!archivo.exists()) return emptyList()
        return archivo.readLines().drop(1).mapNotNull { linea ->
            val partes = linea.trim().split(Regex("\\s+"))
            if (partes.size < 4) return@mapNotNull null
            val ip = partes[0]
            val mac = partes[3]
            if (mac == "00:00:00:00:00:00") return@mapNotNull null
            mapOf("ip" to ip, "mac" to mac)
        }
    }

    private fun tocar(texto: String): String {
        val servicio = AuraAccessibilityService.instancia
            ?: throw ErrorAura("SIN_ACCESO", "El servicio de accesibilidad de Aura no está activo.")
        return servicio.tocarTexto(texto)
    }

    private fun escribir(texto: String): String {
        val servicio = AuraAccessibilityService.instancia
            ?: throw ErrorAura("SIN_ACCESO", "El servicio de accesibilidad de Aura no está activo.")
        return servicio.escribirEnCampo(texto)
    }

    private fun leerNdef(etiqueta: Tag): String? {
        val ndef = Ndef.get(etiqueta) ?: return null
        val mensaje = ndef.cachedNdefMessage ?: return null
        return mensaje.records.joinToString("\n") { registro ->
            val carga = registro.payload
            if (carga.isEmpty()) return@joinToString ""
            val idioma = carga[0].toInt() and 0x3F
            if (carga.size > idioma + 1) {
                String(carga, idioma + 1, carga.size - idioma - 1, Charsets.UTF_8)
            } else {
                String(carga, Charsets.UTF_8)
            }
        }.trim().ifEmpty { null }
    }

    companion object {
        @Volatile var ultimaEtiqueta: Tag? = null
        @Volatile var ultimoTextoNfc: String? = null
    }
}
