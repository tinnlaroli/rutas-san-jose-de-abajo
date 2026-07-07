package com.tuusuario.rutas.rutas.widgets

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import com.tuusuario.rutas.rutas.R

class RutasButtonsWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        appWidgetIds.forEach { appWidgetId ->
            val views = RemoteViews(context.packageName, R.layout.rutas_buttons_widget)
            views.setOnClickPendingIntent(
                R.id.buttonBarreal,
                actionIntent(context, WidgetButtonReceiver.ACTION_BARREAL)
            )
            views.setOnClickPendingIntent(
                R.id.buttonSantaElena,
                actionIntent(context, WidgetButtonReceiver.ACTION_SANTA_ELENA)
            )
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    private fun actionIntent(context: Context, action: String): PendingIntent {
        val intent = Intent(context, WidgetButtonReceiver::class.java).apply {
            this.action = action
        }
        return PendingIntent.getBroadcast(
            context,
            action.hashCode(),
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
    }
}
