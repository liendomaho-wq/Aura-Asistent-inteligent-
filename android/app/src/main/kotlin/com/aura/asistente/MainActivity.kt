package com.aura.asistente

import android.content.Intent
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Actividad principal. Usa FlutterFragmentActivity porque local_auth (huella)
 * necesita una FragmentActivity para mostrar el diálogo biométrico.
 */
class MainActivity : FlutterFragmentActivity() {
    private var puente: PuenteNativo? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val nuevoPuente = PuenteNativo(this)
        puente = nuevoPuente
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL)
            .setMethodCallHandler(nuevoPuente)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == PuenteFase2.CODIGO_PERMISO) {
            val concedido = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            PuenteFase2.permisoPendiente.let {
                PuenteFase2.permisoPendiente = null
                it?.success(concedido)
            }
        }
    }

    override fun onDestroy() {
        puente?.liberar()
        puente = null
        super.onDestroy()
    }

    companion object {
        const val CANAL = "aura/nativo"
    }
}
