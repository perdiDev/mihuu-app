package com.perdi.mihuu

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class MihuuHomeWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_TOGGLE_PRIVACY) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val currentHidden = prefs.getBoolean(KEY_HIDDEN, false)
            prefs.edit().putBoolean(KEY_HIDDEN, !currentHidden).apply()
            refreshAll(context)
        }
    }

    companion object {
        const val PREFS_NAME = "mihuu_home_widget_prefs"
        const val KEY_BALANCE_TEXT = "balance_text"
        const val KEY_HIDDEN = "balance_hidden"
        const val EXTRA_WIDGET_ACTION = "mihuu_widget_action"
        const val ACTION_ADD_TRANSACTION = "add_transaction"
        const val ACTION_SCAN_RECEIPT = "scan_receipt"
        const val ACTION_TOGGLE_PRIVACY = "com.perdi.mihuu.TOGGLE_WIDGET_PRIVACY"

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, MihuuHomeWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            for (id in ids) {
                updateAppWidget(context, manager, id)
            }
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val hidden = prefs.getBoolean(KEY_HIDDEN, false)
            val rawBalance = prefs.getString(KEY_BALANCE_TEXT, "Rp0") ?: "Rp0"
            val displayBalance = if (hidden) "Rp ••••••" else rawBalance

            val views = RemoteViews(context.packageName, R.layout.mihuu_home_widget)
            views.setTextViewText(R.id.widget_balance_value, displayBalance)
            views.setTextViewText(
                R.id.widget_toggle_privacy,
                if (hidden) "Intip" else "Sembunyikan"
            )

            // Toggle privacy directly on widget
            val toggleIntent = Intent(context, MihuuHomeWidgetProvider::class.java).apply {
                action = ACTION_TOGGLE_PRIVACY
            }
            val togglePending = PendingIntent.getBroadcast(
                context,
                1001,
                toggleIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_toggle_privacy, togglePending)

            // + Catat shortcut
            val addIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(EXTRA_WIDGET_ACTION, ACTION_ADD_TRANSACTION)
            }
            val addPending = PendingIntent.getActivity(
                context,
                1002,
                addIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_btn_add, addPending)

            // Scan Struk shortcut
            val scanIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(EXTRA_WIDGET_ACTION, ACTION_SCAN_RECEIPT)
            }
            val scanPending = PendingIntent.getActivity(
                context,
                1003,
                scanIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_btn_scan, scanPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
