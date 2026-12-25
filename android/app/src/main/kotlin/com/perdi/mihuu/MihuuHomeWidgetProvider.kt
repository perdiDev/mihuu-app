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

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        updateAppWidget(context, appWidgetManager, appWidgetId)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val config = MihuuWidgetConfig.loadConfig(context)
        when (intent.action) {
            ACTION_TOGGLE_PRIVACY -> {
                MihuuWidgetConfig.togglePrivacy(context)
                refreshAll(context)
            }
            ACTION_CYCLE_MODE -> {
                MihuuWidgetConfig.cycleMode(context)
                refreshAll(context)
            }
            ACTION_QUICK_LOG_1 -> {
                MihuuWidgetConfig.recordQuickExpense(
                    context,
                    config.quickPreset1Label,
                    config.quickPreset1Amount
                )
                refreshAll(context)
            }
            ACTION_QUICK_LOG_2 -> {
                MihuuWidgetConfig.recordQuickExpense(
                    context,
                    config.quickPreset2Label,
                    config.quickPreset2Amount
                )
                refreshAll(context)
            }
            ACTION_UNDO_LAST -> {
                MihuuWidgetConfig.undoLastPending(context)
                refreshAll(context)
            }
            ACTION_PET_CHARACTER -> {
                MihuuWidgetConfig.triggerPetReaction(context)
                refreshAll(context)
            }
            ACTION_COUNTER_DEC -> {
                MihuuWidgetConfig.adjustCounter(context, -5000L)
                refreshAll(context)
            }
            ACTION_COUNTER_INC_5 -> {
                MihuuWidgetConfig.adjustCounter(context, 5000L)
                refreshAll(context)
            }
            ACTION_COUNTER_INC_10 -> {
                MihuuWidgetConfig.adjustCounter(context, 10000L)
                refreshAll(context)
            }
            ACTION_COUNTER_SAVE -> {
                val snap = MihuuWidgetConfig.loadSnapshot(context)
                if (snap.counterDraftAmount > 0L) {
                    MihuuWidgetConfig.recordQuickExpense(
                        context,
                        "Catat Cepat",
                        snap.counterDraftAmount
                    )
                }
                refreshAll(context)
            }
        }
    }

    companion object {
        const val PREFS_NAME = MihuuWidgetConfig.PREFS_NAME
        const val KEY_BALANCE_TEXT = MihuuWidgetConfig.KEY_BALANCE_TEXT
        const val KEY_HIDDEN = MihuuWidgetConfig.KEY_HIDDEN
        const val EXTRA_WIDGET_ACTION = "mihuu_widget_action"
        const val ACTION_ADD_TRANSACTION = "add_transaction"
        const val ACTION_SCAN_RECEIPT = "scan_receipt"

        const val ACTION_TOGGLE_PRIVACY = "com.perdi.mihuu.TOGGLE_WIDGET_PRIVACY"
        const val ACTION_CYCLE_MODE = "com.perdi.mihuu.WIDGET_CYCLE_MODE"
        const val ACTION_QUICK_LOG_1 = "com.perdi.mihuu.WIDGET_QUICK_LOG_1"
        const val ACTION_QUICK_LOG_2 = "com.perdi.mihuu.WIDGET_QUICK_LOG_2"
        const val ACTION_UNDO_LAST = "com.perdi.mihuu.WIDGET_UNDO_LAST"
        const val ACTION_PET_CHARACTER = "com.perdi.mihuu.WIDGET_PET_CHARACTER"
        const val ACTION_COUNTER_DEC = "com.perdi.mihuu.WIDGET_COUNTER_DEC"
        const val ACTION_COUNTER_INC_5 = "com.perdi.mihuu.WIDGET_COUNTER_INC_5"
        const val ACTION_COUNTER_INC_10 = "com.perdi.mihuu.WIDGET_COUNTER_INC_10"
        const val ACTION_COUNTER_SAVE = "com.perdi.mihuu.WIDGET_COUNTER_SAVE"

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val fullComponent = ComponentName(context, MihuuHomeWidgetProvider::class.java)
            for (id in manager.getAppWidgetIds(fullComponent)) {
                updateAppWidget(context, manager, id)
            }
            MihuuCompactWidgetProvider.refreshAll(context)
        }

        fun pendingIntentForAction(
            context: Context,
            actionKey: String,
            requestCode: Int
        ): PendingIntent {
            val broadcastAction = when (actionKey) {
                "togglePrivacy" -> ACTION_TOGGLE_PRIVACY
                "quickLog1" -> ACTION_QUICK_LOG_1
                "quickLog2" -> ACTION_QUICK_LOG_2
                "cycleMode" -> ACTION_CYCLE_MODE
                "petCharacter" -> ACTION_PET_CHARACTER
                else -> null
            }
            if (broadcastAction != null) {
                val intent = Intent(context, MihuuHomeWidgetProvider::class.java).apply {
                    action = broadcastAction
                }
                return PendingIntent.getBroadcast(
                    context,
                    requestCode,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            }
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                when (actionKey) {
                    "openAddTransaction" -> putExtra(EXTRA_WIDGET_ACTION, ACTION_ADD_TRANSACTION)
                    "openScanReceipt" -> putExtra(EXTRA_WIDGET_ACTION, ACTION_SCAN_RECEIPT)
                }
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        fun actionLabel(actionKey: String, config: MihuuWidgetConfigData, hidden: Boolean): String {
            return when (actionKey) {
                "togglePrivacy" -> if (hidden) "Intip" else "Tutup"
                "quickLog1" -> "+ ${config.quickPreset1Label}"
                "quickLog2" -> "+ ${config.quickPreset2Label}"
                "cycleMode" -> "Mode"
                "petCharacter" -> "Elus"
                "openAddTransaction" -> "+ Catat"
                "openScanReceipt" -> "Scan Struk"
                else -> "Buka"
            }
        }

        private fun bindBroadcast(context: Context, views: RemoteViews, viewId: Int, action: String, reqCode: Int) {
            val intent = Intent(context, MihuuHomeWidgetProvider::class.java).apply {
                this.action = action
            }
            val pending = PendingIntent.getBroadcast(
                context,
                reqCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(viewId, pending)
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val config = MihuuWidgetConfig.loadConfig(context)
            val snap = MihuuWidgetConfig.loadSnapshot(context)
            val views = RemoteViews(context.packageName, R.layout.mihuu_home_widget)

            // 1. Custom rounded + transparent background matching widget's real aspect ratio
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val widthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, 320).coerceIn(180, 520)
            val heightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 148).coerceIn(100, 320)
            val bgWidthPx = (widthDp * 2).coerceIn(360, 880)
            val bgHeightPx = (heightDp * 2).coerceIn(200, 540)
            views.setImageViewBitmap(
                R.id.widget_bg_image,
                MihuuWidgetRenderer.renderCardBackground(
                    context,
                    config,
                    widthPx = bgWidthPx,
                    heightPx = bgHeightPx
                )
            )

            // 2. Character slot (placed in dedicated hero band so it never collides with pills)
            views.setViewVisibility(R.id.char_slot_left, View.GONE)
            views.setViewVisibility(R.id.char_slot_right, View.GONE)
            if (config.characterEnabled) {
                val now = System.currentTimeMillis()
                val isHappy = now < snap.happyUntilMs
                val useLeftSlot = config.characterPosition == "topLeft" ||
                    config.characterPosition == "bottomLeft"
                val activeSlot = if (useLeftSlot) R.id.char_slot_left else R.id.char_slot_right
                val staticId = if (useLeftSlot) R.id.char_static_left else R.id.char_static_right
                val animId = if (useLeftSlot) R.id.char_anim_left else R.id.char_anim_right
                val frameIds = if (useLeftSlot) {
                    listOf(R.id.char_l_f0, R.id.char_l_f1, R.id.char_l_f2, R.id.char_l_f3)
                } else {
                    listOf(R.id.char_r_f0, R.id.char_r_f1, R.id.char_r_f2, R.id.char_r_f3)
                }

                views.setViewVisibility(activeSlot, View.VISIBLE)
                if (config.characterAnimated) {
                    views.setViewVisibility(staticId, View.GONE)
                    views.setViewVisibility(animId, View.VISIBLE)
                    for (i in 0 until 4) {
                        views.setImageViewBitmap(
                            frameIds[i],
                            MihuuWidgetRenderer.renderCharacterFrame(config, i, isHappy)
                        )
                    }
                } else {
                    views.setViewVisibility(animId, View.GONE)
                    views.setViewVisibility(staticId, View.VISIBLE)
                    views.setImageViewBitmap(
                        staticId,
                        MihuuWidgetRenderer.renderCharacterFrame(config, 0, isHappy)
                    )
                }
                bindBroadcast(context, views, activeSlot, ACTION_PET_CHARACTER, 1100)
            }

            // 3. Contrast-safe colors & header pills
            val primaryFg = MihuuWidgetRenderer.contrastingForeground(config.accentColor)
            val softPillFg = MihuuWidgetRenderer.softPillForeground(
                config.accentColor,
                config.backgroundColor
            )
            val softPillStroke = MihuuWidgetRenderer.withAlpha(config.accentColor, 0.30f)
            val pillRadius = (config.cornerRadiusDp * 0.45f).coerceIn(6f, 12f)

            views.setImageViewBitmap(
                R.id.widget_mode_bg,
                MihuuWidgetRenderer.renderPillBackground(
                    context,
                    config.accentColor,
                    alphaRatio = 0.16f,
                    radiusDp = pillRadius,
                    widthPx = 112,
                    heightPx = 48,
                    strokeColor = softPillStroke
                )
            )
            views.setTextColor(R.id.widget_mode_label, softPillFg)
            bindBroadcast(context, views, R.id.widget_btn_mode, ACTION_CYCLE_MODE, 1004)

            views.setImageViewBitmap(
                R.id.widget_privacy_bg,
                MihuuWidgetRenderer.renderPillBackground(
                    context,
                    config.accentColor,
                    alphaRatio = 0.16f,
                    radiusDp = pillRadius,
                    widthPx = 112,
                    heightPx = 48,
                    strokeColor = softPillStroke
                )
            )
            views.setTextViewText(R.id.widget_privacy_label, if (snap.hidden) "Intip" else "Tutup")
            views.setTextColor(R.id.widget_privacy_label, softPillFg)
            bindBroadcast(context, views, R.id.widget_toggle_privacy, ACTION_TOGGLE_PRIVACY, 1001)

            val titleText = when (config.mode) {
                "quickExpense" -> "Catat Cepat"
                "dailyTracker" -> "Pengeluaran Hari Ini"
                "quickCounter" -> "Penghitung Nominal"
                else -> "Sisa Saldo Bulan Ini"
            }
            val mainValueText = when (config.mode) {
                "dailyTracker" -> if (snap.hidden) "Rp ••••••" else snap.todayExpenseText
                "quickCounter" -> MihuuWidgetConfig.formatRupiah(snap.counterDraftAmount)
                else -> if (snap.hidden) "Rp ••••••" else snap.balanceText
            }
            val mutedTextColor = MihuuWidgetRenderer.withAlpha(config.textColor, 0.72f)

            views.setImageViewBitmap(
                R.id.widget_title_image,
                MihuuWidgetRenderer.renderTextBitmap(
                    context,
                    titleText,
                    config.fontFamilyName,
                    11f,
                    mutedTextColor,
                    bold = true,
                    maxWidthPx = 340
                )
            )
            views.setImageViewBitmap(
                R.id.widget_balance_image,
                MihuuWidgetRenderer.renderTextBitmap(
                    context,
                    mainValueText,
                    config.fontFamilyName,
                    22f,
                    config.textColor,
                    bold = true,
                    maxWidthPx = 440
                )
            )

            // 4. Sub-info row & progress bar
            val showRecentStatus = snap.lastStatusMessage.isNotEmpty() &&
                (System.currentTimeMillis() - snap.lastStatusTimestamp) < 12000L
            val subText = when {
                showRecentStatus -> snap.lastStatusMessage
                config.mode == "dailyTracker" -> "Ketuk tombol untuk tambah cepat"
                config.mode == "quickExpense" -> "Sekali ketuk, tercatat tanpa buka app"
                config.mode == "quickCounter" -> "Atur nominal lalu tekan Simpan"
                config.showIncomeExpenseRow -> "Masuk ${snap.incomeText} • Keluar ${snap.expenseText}"
                else -> ""
            }
            views.setTextViewText(R.id.widget_sub_info, subText)
            views.setTextColor(R.id.widget_sub_info, mutedTextColor)

            if (config.mode == "dailyTracker") {
                val ratio = (snap.todayExpense.toFloat() / 150000f).coerceIn(0f, 1f)
                views.setViewVisibility(R.id.widget_progress_image, View.VISIBLE)
                views.setImageViewBitmap(
                    R.id.widget_progress_image,
                    MihuuWidgetRenderer.renderProgressBar(
                        ratio = ratio,
                        trackColor = MihuuWidgetRenderer.withAlpha(config.textColor, 0.14f),
                        fillColor = config.accentColor
                    )
                )
            } else {
                views.setViewVisibility(R.id.widget_progress_image, View.GONE)
            }

            // 5. Action rows
            val btnRadius = (config.cornerRadiusDp * 0.50f).coerceIn(8f, 16f)
            if (config.mode == "quickCounter") {
                views.setViewVisibility(R.id.widget_action_row, View.GONE)
                views.setViewVisibility(R.id.widget_counter_row, View.VISIBLE)

                val softCounterBg = MihuuWidgetRenderer.renderPillBackground(
                    context,
                    config.accentColor,
                    alphaRatio = 0.16f,
                    radiusDp = btnRadius,
                    widthPx = 140,
                    heightPx = 68,
                    strokeColor = softPillStroke
                )
                val saveBg = MihuuWidgetRenderer.renderPillBackground(
                    context,
                    config.accentColor,
                    alphaRatio = 1f,
                    radiusDp = btnRadius,
                    widthPx = 168,
                    heightPx = 68
                )
                views.setImageViewBitmap(R.id.widget_counter_dec_bg, softCounterBg)
                views.setTextColor(R.id.widget_counter_dec_text, softPillFg)
                views.setImageViewBitmap(R.id.widget_counter_inc5_bg, softCounterBg)
                views.setTextColor(R.id.widget_counter_inc5_text, softPillFg)
                views.setImageViewBitmap(R.id.widget_counter_inc10_bg, softCounterBg)
                views.setTextColor(R.id.widget_counter_inc10_text, softPillFg)
                views.setImageViewBitmap(R.id.widget_counter_save_bg, saveBg)
                views.setTextColor(R.id.widget_counter_save_text, primaryFg)

                bindBroadcast(context, views, R.id.widget_counter_dec, ACTION_COUNTER_DEC, 1201)
                bindBroadcast(context, views, R.id.widget_counter_inc5, ACTION_COUNTER_INC_5, 1202)
                bindBroadcast(context, views, R.id.widget_counter_inc10, ACTION_COUNTER_INC_10, 1203)
                bindBroadcast(context, views, R.id.widget_counter_save, ACTION_COUNTER_SAVE, 1204)
            } else {
                views.setViewVisibility(R.id.widget_counter_row, View.GONE)
                views.setViewVisibility(R.id.widget_action_row, View.VISIBLE)

                views.setImageViewBitmap(
                    R.id.widget_btn_primary_bg,
                    MihuuWidgetRenderer.renderPillBackground(
                        context,
                        config.accentColor,
                        alphaRatio = 1f,
                        radiusDp = btnRadius,
                        widthPx = 240,
                        heightPx = 68
                    )
                )
                views.setImageViewBitmap(
                    R.id.widget_btn_secondary_bg,
                    MihuuWidgetRenderer.renderPillBackground(
                        context,
                        config.accentColor,
                        alphaRatio = 0.16f,
                        radiusDp = btnRadius,
                        widthPx = 240,
                        heightPx = 68,
                        strokeColor = softPillStroke
                    )
                )

                val pAction = if (config.mode == "quickExpense") "quickLog1" else config.primaryAction
                val sAction = if (config.mode == "quickExpense") "quickLog2" else config.secondaryAction

                views.setTextViewText(R.id.widget_btn_primary_text, actionLabel(pAction, config, snap.hidden))
                views.setTextColor(R.id.widget_btn_primary_text, primaryFg)
                views.setOnClickPendingIntent(
                    R.id.widget_btn_primary,
                    pendingIntentForAction(context, pAction, 1002)
                )

                views.setTextViewText(R.id.widget_btn_secondary_text, actionLabel(sAction, config, snap.hidden))
                views.setTextColor(R.id.widget_btn_secondary_text, softPillFg)
                views.setOnClickPendingIntent(
                    R.id.widget_btn_secondary,
                    pendingIntentForAction(context, sAction, 1003)
                )

                if (snap.pendingCount > 0) {
                    views.setViewVisibility(R.id.widget_btn_undo, View.VISIBLE)
                    views.setImageViewBitmap(
                        R.id.widget_btn_undo_bg,
                        MihuuWidgetRenderer.renderPillBackground(
                            context,
                            config.accentColor,
                            alphaRatio = 0.16f,
                            radiusDp = btnRadius,
                            widthPx = 112,
                            heightPx = 68,
                            strokeColor = softPillStroke
                        )
                    )
                    views.setTextColor(R.id.widget_btn_undo_text, softPillFg)
                    bindBroadcast(context, views, R.id.widget_btn_undo, ACTION_UNDO_LAST, 1009)
                } else {
                    views.setViewVisibility(R.id.widget_btn_undo, View.GONE)
                }
            }

            // Tap balance to open app
            val openAppIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openAppPending = PendingIntent.getActivity(
                context,
                1010,
                openAppIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_balance_image, openAppPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
