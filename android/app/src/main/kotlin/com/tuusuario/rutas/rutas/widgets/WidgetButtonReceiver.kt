package com.tuusuario.rutas.rutas.widgets

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.tuusuario.rutas.rutas.MainActivity

class WidgetButtonReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val launchIntent = Intent(context, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            putExtra("widget_action", intent.action)
        }
        context.startActivity(launchIntent)
    }

    companion object {
        const val ACTION_BARREAL = "com.tuusuario.rutas.rutas.ACTION_BARREAL"
        const val ACTION_SANTA_ELENA = "com.tuusuario.rutas.rutas.ACTION_SANTA_ELENA"
    }
}
