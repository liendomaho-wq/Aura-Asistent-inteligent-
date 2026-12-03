package com.aura.asistente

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

    override fun onDestroy() {
        puente?.liberar()
        puente = null
        super.onDestroy()
    }

    companion object {
        const val CANAL = "aura/nativo"
    }
}
