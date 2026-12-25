package com.perdi.mihuu

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews

class MihuuCompactWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        updateAppWidget(context, appWidgetManager, appWidgetId)
    }

    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, MihuuCompactWidgetProvider::class.java)
            for (id in manager.getAppWidgetIds(component)) {
                updateAppWidget(context, manager, id)
            }
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val config = MihuuWidgetConfig.loadConfig(context)
            val snap = MihuuWidgetConfig.loadSnapshot(context)
            val views = RemoteViews(context.packageName, R.layout.mihuu_compact_widget)

            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val widthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, 160).coerceIn(110, 320)
            val heightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 148).coerceIn(110, 320)
            views.setImageViewBitmap(
                R.id.compact_bg_image,
                MihuuWidgetRenderer.renderCardBackground(
                    context,
                    config,
                    widthPx = (widthDp * 2).coerceIn(220, 640),
                    heightPx = (heightDp * 2).coerceIn(220, 640)
                )
            )

            if (config.characterEnabled) {
                val isHappy = System.currentTimeMillis() < snap.happyUntilMs
                views.setViewVisibility(R.id.compact_char_slot, View.VISIBLE)
                if (config.characterAnimated) {
                    views.setViewVisibility(R.id.compact_char_static, View.GONE)
                    views.setViewVisibility(R.id.compact_char_anim, View.VISIBLE)
                    val frameIds = listOf(R.id.compact_f0, R.id.compact_f1, R.id.compact_f2, R.id.compact_f3)
                    for (i in 0 until 4) {
                        views.setImageViewBitmap(
                            frameIds[i],
                            MihuuWidgetRenderer.renderCharacterFrame(config, i, isHappy, widthPx = 96, heightPx = 84)
                        )
                    }
                } else {
                    views.setViewVisibility(R.id.compact_char_anim, View.GONE)
                    views.setViewVisibility(R.id.compact_char_static, View.VISIBLE)
                    views.setImageViewBitmap(
                        R.id.compact_char_static,
                        MihuuWidgetRenderer.renderCharacterFrame(config, 0, isHappy, widthPx = 96, heightPx = 84)
                    )
                }
                val petIntent = Intent(context, MihuuHomeWidgetProvider::class.java).apply {
                    action = MihuuHomeWidgetProvider.ACTION_PET_CHARACTER
                }
                views.setOnClickPendingIntent(
                    R.id.compact_char_slot,
                    PendingIntent.getBroadcast(
                        context,
                        2100,
                        petIntent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
                )
            } else {
                views.setViewVisibility(R.id.compact_char_slot, View.GONE)
            }

            val mutedColor = MihuuWidgetRenderer.withAlpha(config.textColor, 0.72f)
            views.setImageViewBitmap(
                R.id.compact_title_image,
                MihuuWidgetRenderer.renderTextBitmap(
                    context,
                    "Mihuu",
                    config.fontFamilyName,
                    11f,
                    mutedColor,
                    bold = true,
                    maxWidthPx = 180
                )
            )
            val displayValue = if (snap.hidden) "Rp •••" else snap.balanceText
            views.setImageViewBitmap(
                R.id.compact_balance_image,
                MihuuWidgetRenderer.renderTextBitmap(
                    context,
                    displayValue,
                    config.fontFamilyName,
                    18f,
                    config.textColor,
                    bold = true,
                    maxWidthPx = 220
                )
            )

            val toggleIntent = Intent(context, MihuuHomeWidgetProvider::class.java).apply {
                action = MihuuHomeWidgetProvider.ACTION_TOGGLE_PRIVACY
            }
            views.setOnClickPendingIntent(
                R.id.compact_balance_image,
                PendingIntent.getBroadcast(
                    context,
                    2101,
                    toggleIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            )

            val btnRadius = (config.cornerRadiusDp * 0.50f).coerceIn(8f, 16f)
            views.setImageViewBitmap(
                R.id.compact_btn_primary_bg,
                MihuuWidgetRenderer.renderPillBackground(context, config.accentColor, 1f, btnRadius, 180, 60)
            )
            views.setTextViewText(
                R.id.compact_btn_primary_text,
                MihuuHomeWidgetProvider.actionLabel(config.primaryAction, config, snap.hidden)
            )
            views.setTextColor(
                R.id.compact_btn_primary_text,
                MihuuWidgetRenderer.contrastingForeground(config.accentColor)
            )
            views.setOnClickPendingIntent(
                R.id.compact_btn_primary,
                MihuuHomeWidgetProvider.pendingIntentForAction(context, config.primaryAction, 2102)
            )

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
