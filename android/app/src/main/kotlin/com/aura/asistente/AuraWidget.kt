package com.aura.asistente

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/** Widget que abre Aura. No muestra datos privados en la pantalla de inicio. */
class AuraWidget : AppWidgetProvider() {
    override fun onUpdate(contexto: Context, gestor: AppWidgetManager, ids: IntArray) {
        val intent = Intent(contexto, MainActivity::class.java)
        val pending = PendingIntent.getActivity(
            contexto,
            0,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        for (id in ids) {
            val vistas = RemoteViews(contexto.packageName, R.layout.aura_widget)
            vistas.setOnClickPendingIntent(R.id.widget_raiz, pending)
            gestor.updateAppWidget(id, vistas)
        }
    }
}
