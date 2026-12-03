package com.aura.asistente

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.PixelFormat
import android.media.session.MediaSession
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import android.view.Gravity
import android.view.KeyEvent
import android.view.WindowManager
import android.widget.Button

/**
 * Mantiene el proceso en primer plano mientras Aura escucha «Oye Aura»
 * y, si el usuario lo permitió, muestra un botón flotante.
 *
 * El reconocimiento lo hace Vosk dentro de Flutter. Este servicio no inventa
 * que oyó la frase: solo sostiene el micrófono y el botón.
 */
class AuraEscuchaService : Service() {

    private var boton: Button? = null
    private var sesion: MediaSession? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACCION_DETENER) {
            detener()
            return START_NOT_STICKY
        }
        mostrarNotificacion()
        mostrarBotonSiSePuede()
        prepararBotonDeAuricular()
        activa = true
        return START_STICKY
    }

    private fun mostrarNotificacion() {
        val avisos = getSystemService(NotificationManager::class.java)
        avisos.createNotificationChannel(
            NotificationChannel(CANAL, "Escucha de Aura", NotificationManager.IMPORTANCE_LOW),
        )
        val abrir = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).putExtra(EXTRA_ESCUCHAR, true),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val aviso = Notification.Builder(this, CANAL)
            .setContentTitle("Aura está atenta")
            .setContentText("Escucha «Oye Aura» mientras esta notificación siga activa.")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(abrir)
            .setOngoing(true)
            .build()
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(
                ID_AVISO,
                aviso,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE or ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(ID_AVISO, aviso)
        }
    }

    private fun mostrarBotonSiSePuede() {
        if (!Settings.canDrawOverlays(this) || boton != null) return
        val gestor = getSystemService(WINDOW_SERVICE) as WindowManager
        val vista = Button(this).apply {
            text = "Aura"
            setOnClickListener {
                startActivity(
                    Intent(this@AuraEscuchaService, MainActivity::class.java)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        .putExtra(EXTRA_ESCUCHAR, true),
                )
            }
        }
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT,
        )
        params.gravity = Gravity.END or Gravity.CENTER_VERTICAL
        gestor.addView(vista, params)
        boton = vista
    }

    private fun prepararBotonDeAuricular() {
        if (sesion != null) return
        val media = MediaSession(this, "aura")
        media.setCallback(object : MediaSession.Callback() {
            override fun onMediaButtonEvent(mediaButtonIntent: Intent): Boolean {
                val evento = if (Build.VERSION.SDK_INT >= 33) {
                    mediaButtonIntent.getParcelableExtra(Intent.EXTRA_KEY_EVENT, KeyEvent::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    mediaButtonIntent.getParcelableExtra(Intent.EXTRA_KEY_EVENT)
                }
                if (evento?.keyCode == KeyEvent.KEYCODE_HEADSETHOOK && evento.action == KeyEvent.ACTION_DOWN) {
                    startActivity(
                        Intent(this@AuraEscuchaService, MainActivity::class.java)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            .putExtra(EXTRA_ESCUCHAR, true),
                    )
                    return true
                }
                return super.onMediaButtonEvent(mediaButtonIntent)
            }
        })
        @Suppress("DEPRECATION")
        media.setFlags(MediaSession.FLAG_HANDLES_MEDIA_BUTTONS or MediaSession.FLAG_HANDLES_TRANSPORT_CONTROLS)
        media.isActive = true
        sesion = media
    }

    private fun detener() {
        boton?.let { (getSystemService(WINDOW_SERVICE) as WindowManager).removeView(it) }
        boton = null
        sesion?.release()
        sesion = null
        activa = false
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        boton?.let {
            try {
                (getSystemService(WINDOW_SERVICE) as WindowManager).removeView(it)
            } catch (_: Exception) {
            }
        }
        sesion?.release()
        activa = false
        super.onDestroy()
    }

    companion object {
        const val CANAL = "aura_escucha"
        const val ID_AVISO = 41
        const val ACCION_DETENER = "com.aura.asistente.DETENER_ESCUCHA"
        const val EXTRA_ESCUCHAR = "aura_escuchar"

        @Volatile
        var activa: Boolean = false

        fun iniciar(contexto: Context) {
            val intent = Intent(contexto, AuraEscuchaService::class.java)
            if (Build.VERSION.SDK_INT >= 26) contexto.startForegroundService(intent) else contexto.startService(intent)
        }

        fun detener(contexto: Context) {
            contexto.startService(Intent(contexto, AuraEscuchaService::class.java).setAction(ACCION_DETENER))
        }
    }
}
