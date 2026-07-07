package com.tuusuario.rutas.rutas.widgets

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import com.tuusuario.rutas.rutas.MainActivity
import com.tuusuario.rutas.rutas.R

class RutasWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        appWidgetIds.forEach { appWidgetId ->
            val views = RemoteViews(context.packageName, R.layout.rutas_widget)
            val prefs = context.getSharedPreferences(
                "${context.packageName}.HomeWidgetPreferences",
                Context.MODE_PRIVATE
            )

            val ruta = prefs.getString("proxima_ruta", "Sin datos")
            val hora = prefs.getString("proxima_hora", "--:--")
            val confianza = prefs.getInt("confianza", 0)

            views.setTextViewText(R.id.widgetRoute, ruta)
            views.setTextViewText(R.id.widgetTime, "~$hora")
            views.setTextViewText(R.id.widgetConfidence, "$confianza% confianza")
            views.setOnClickPendingIntent(R.id.widgetContainer, launchPendingIntent(context))

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    companion object {
        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, RutasWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            if (ids.isNotEmpty()) {
                RutasWidgetProvider().onUpdate(context, manager, ids)
            }
        }

        private fun launchPendingIntent(context: Context): PendingIntent {
            val intent = Intent(context, MainActivity::class.java)
            return PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
        }
    }
}
