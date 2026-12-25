package com.perdi.mihuu

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.view.View
import android.widget.RemoteViews

object MihuuShortcutRenderer {
    fun buildLaunchPendingIntent(
        context: Context,
        launchAction: String,
        requestCode: Int,
    ): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(MihuuHomeWidgetProvider.EXTRA_WIDGET_ACTION, launchAction)
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    fun refreshAllShortcutWidgets(context: Context) {
        MihuuDailyActionsWidgetProvider.refreshAll(context)
        MihuuShoppingWidgetProvider.refreshAll(context)
        MihuuWalletGuardWidgetProvider.refreshAll(context)
        MihuuCornerWidgetProvider.refreshAll(context)
    }

    fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        kind: String,
        layoutResId: Int,
        defaultWidthDp: Int,
        defaultHeightDp: Int,
        requestCodeBase: Int,
    ) {
        val globalCfg = MihuuWidgetConfig.loadConfig(context)
        val shortcutCfg = MihuuShortcutWidgetConfig.loadForKind(context, kind)
        val style = shortcutCfg.resolveStyle(globalCfg)
        val views = RemoteViews(context.packageName, layoutResId)

        val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
        val widthDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, 0)
            ?.takeIf { it > 0 } ?: defaultWidthDp
        val heightDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0)
            ?.takeIf { it > 0 } ?: defaultHeightDp
        val aspect = (widthDp.toFloat() / heightDp.coerceAtLeast(48).toFloat()).coerceIn(0.45f, 5.2f)
        val bgW = if (aspect >= 1f) 600 else (380f * aspect).toInt().coerceIn(220, 440)
        val bgH = if (aspect >= 1f) (600f / aspect).toInt().coerceIn(140, 460) else 520

        views.setImageViewBitmap(
            R.id.sc_bg,
            MihuuWidgetRenderer.renderCardBackground(context, style, bgW, bgH),
        )

        // Character slot positioning (left vs right)
        val showChar = style.characterEnabled
        val isLeft = style.characterPosition == "topLeft" || style.characterPosition == "bottomLeft"
        val charFrame = if (style.characterAnimated) {
            ((System.currentTimeMillis() / 1200L) % 4L).toInt()
        } else {
            0
        }
        val charBitmap = if (showChar) {
            MihuuWidgetRenderer.renderCharacterFrame(style, charFrame, false, 96, 84)
        } else {
            null
        }
        if (kind == MihuuShortcutWidgetConfig.KIND_DAILY) {
            views.setViewVisibility(R.id.sc_char_left, if (showChar && isLeft) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.sc_char_right, if (showChar && !isLeft) View.VISIBLE else View.GONE)
            if (charBitmap != null) {
                if (isLeft) {
                    views.setImageViewBitmap(R.id.sc_char_left, charBitmap)
                } else {
                    views.setImageViewBitmap(R.id.sc_char_right, charBitmap)
                }
            }
        } else {
            val showHeader = shortcutCfg.showHeader || showChar
            views.setViewVisibility(R.id.sc_header_row, if (showHeader) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.sc_title, if (shortcutCfg.showHeader) View.VISIBLE else View.GONE)
            if (shortcutCfg.showHeader) {
                views.setImageViewBitmap(
                    R.id.sc_title,
                    MihuuWidgetRenderer.renderTextBitmap(
                        context = context,
                        text = shortcutCfg.displayTitle,
                        fontFamilyName = style.fontFamilyName,
                        textSizeSp = if (kind == MihuuShortcutWidgetConfig.KIND_GUARD) 13f else 11.5f,
                        color = style.textColor,
                        bold = true,
                        maxWidthPx = 360,
                    ),
                )
            }
            views.setViewVisibility(R.id.sc_char_left, if (showChar && isLeft) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.sc_char_right, if (showChar && !isLeft) View.VISIBLE else View.GONE)
            if (charBitmap != null) {
                if (isLeft) {
                    views.setImageViewBitmap(R.id.sc_char_left, charBitmap)
                } else {
                    views.setImageViewBitmap(R.id.sc_char_right, charBitmap)
                }
            }
        }

        // Render the 4 shortcut slots
        val slotContainers = intArrayOf(R.id.sc_slot_0, R.id.sc_slot_1, R.id.sc_slot_2, R.id.sc_slot_3)
        val slotBgs = intArrayOf(R.id.sc_slot_0_bg, R.id.sc_slot_1_bg, R.id.sc_slot_2_bg, R.id.sc_slot_3_bg)
        val slotIcons = intArrayOf(R.id.sc_slot_0_icon, R.id.sc_slot_1_icon, R.id.sc_slot_2_icon, R.id.sc_slot_3_icon)
        val slotLabels = intArrayOf(R.id.sc_slot_0_label, R.id.sc_slot_1_label, R.id.sc_slot_2_label, R.id.sc_slot_3_label)

        val pillBgAlpha = when (shortcutCfg.buttonStyle) {
            "softPill" -> 0.16f
            "outline" -> 0.04f
            else -> 0.0f
        }
        val pillStroke = when (shortcutCfg.buttonStyle) {
            "softPill" -> MihuuWidgetRenderer.withAlpha(style.accentColor, 0.24f)
            "outline" -> MihuuWidgetRenderer.withAlpha(style.textColor, 0.28f)
            else -> Color.TRANSPARENT
        }
        val fgColor = if (shortcutCfg.buttonStyle == "transparent") {
            style.textColor
        } else {
            MihuuWidgetRenderer.softPillForeground(style.accentColor, style.backgroundColor)
        }
        val pillRadius = (style.cornerRadiusDp * 0.7f).coerceIn(10f, 20f)
        val pillW = when (kind) {
            MihuuShortcutWidgetConfig.KIND_CORNER -> 300
            MihuuShortcutWidgetConfig.KIND_GUARD -> 260
            else -> 160
        }
        val pillH = when (kind) {
            MihuuShortcutWidgetConfig.KIND_DAILY -> 76
            MihuuShortcutWidgetConfig.KIND_GUARD -> 84
            else -> 96
        }

        val items = shortcutCfg.slotIds.map { MihuuShortcutWidgetConfig.itemById(it) }
        for (i in 0 until 4) {
            val item = items[i]
            val showBg = shortcutCfg.buttonStyle != "transparent"
            views.setViewVisibility(slotBgs[i], if (showBg) View.VISIBLE else View.GONE)
            if (showBg) {
                views.setImageViewBitmap(
                    slotBgs[i],
                    MihuuWidgetRenderer.renderPillBackground(
                        context = context,
                        fillColor = style.accentColor,
                        alphaRatio = pillBgAlpha,
                        radiusDp = pillRadius,
                        widthPx = pillW,
                        heightPx = pillH,
                        strokeColor = pillStroke,
                    ),
                )
            }
            views.setImageViewBitmap(
                slotIcons[i],
                renderIconBitmap(item.iconKey, fgColor, 56),
            )
            views.setViewVisibility(slotLabels[i], if (shortcutCfg.showLabels) View.VISIBLE else View.GONE)
            if (shortcutCfg.showLabels) {
                val labelText = when (kind) {
                    MihuuShortcutWidgetConfig.KIND_GUARD,
                    MihuuShortcutWidgetConfig.KIND_CORNER -> item.label
                    else -> item.shortLabel
                }
                views.setImageViewBitmap(
                    slotLabels[i],
                    MihuuWidgetRenderer.renderTextBitmap(
                        context = context,
                        text = labelText,
                        fontFamilyName = style.fontFamilyName,
                        textSizeSp = if (kind == MihuuShortcutWidgetConfig.KIND_DAILY) 9.5f else 11f,
                        color = style.textColor,
                        bold = true,
                        maxWidthPx = if (kind == MihuuShortcutWidgetConfig.KIND_DAILY) 128 else 240,
                    ),
                )
            }
            views.setOnClickPendingIntent(
                slotContainers[i],
                buildLaunchPendingIntent(context, item.launchAction, requestCodeBase + i),
            )
        }

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    private fun renderIconBitmap(iconKey: String, color: Int, sizePx: Int = 56): Bitmap {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val s = sizePx.toFloat()
        val stroke = (s * 0.085f).coerceAtLeast(3.0f)
        val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            style = Paint.Style.STROKE
            strokeWidth = stroke
            strokeCap = Paint.Cap.ROUND
            strokeJoin = Paint.Join.ROUND
        }
        val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            style = Paint.Style.FILL
        }

        when (iconKey) {
            "plus" -> {
                canvas.drawLine(s * 0.5f, s * 0.22f, s * 0.5f, s * 0.78f, p)
                canvas.drawLine(s * 0.22f, s * 0.5f, s * 0.78f, s * 0.5f, p)
            }
            "camera" -> {
                canvas.drawRoundRect(RectF(s * 0.14f, s * 0.30f, s * 0.86f, s * 0.78f), s * 0.1f, s * 0.1f, p)
                canvas.drawCircle(s * 0.5f, s * 0.54f, s * 0.14f, p)
                canvas.drawLine(s * 0.36f, s * 0.30f, s * 0.43f, s * 0.20f, p)
                canvas.drawLine(s * 0.43f, s * 0.20f, s * 0.57f, s * 0.20f, p)
                canvas.drawLine(s * 0.57f, s * 0.20f, s * 0.64f, s * 0.30f, p)
            }
            "inbox" -> {
                canvas.drawRoundRect(RectF(s * 0.16f, s * 0.22f, s * 0.84f, s * 0.78f), s * 0.1f, s * 0.1f, p)
                val path = Path().apply {
                    moveTo(s * 0.16f, s * 0.56f)
                    lineTo(s * 0.36f, s * 0.56f)
                    lineTo(s * 0.42f, s * 0.65f)
                    lineTo(s * 0.58f, s * 0.65f)
                    lineTo(s * 0.64f, s * 0.56f)
                    lineTo(s * 0.84f, s * 0.56f)
                }
                canvas.drawPath(path, p)
            }
            "cart" -> {
                val path = Path().apply {
                    moveTo(s * 0.14f, s * 0.24f)
                    lineTo(s * 0.26f, s * 0.24f)
                    lineTo(s * 0.36f, s * 0.62f)
                    lineTo(s * 0.78f, s * 0.62f)
                    lineTo(s * 0.86f, s * 0.34f)
                    lineTo(s * 0.30f, s * 0.34f)
                }
                canvas.drawPath(path, p)
                canvas.drawCircle(s * 0.40f, s * 0.76f, s * 0.06f, fill)
                canvas.drawCircle(s * 0.72f, s * 0.76f, s * 0.06f, fill)
            }
            "percent" -> {
                canvas.drawLine(s * 0.74f, s * 0.26f, s * 0.26f, s * 0.74f, p)
                canvas.drawCircle(s * 0.30f, s * 0.30f, s * 0.10f, p)
                canvas.drawCircle(s * 0.70f, s * 0.70f, s * 0.10f, p)
            }
            "tag" -> {
                val path = Path().apply {
                    moveTo(s * 0.20f, s * 0.20f)
                    lineTo(s * 0.52f, s * 0.20f)
                    lineTo(s * 0.82f, s * 0.50f)
                    lineTo(s * 0.50f, s * 0.82f)
                    lineTo(s * 0.20f, s * 0.52f)
                    close()
                }
                canvas.drawPath(path, p)
                canvas.drawCircle(s * 0.36f, s * 0.36f, s * 0.055f, fill)
            }
            "coins" -> {
                canvas.drawCircle(s * 0.42f, s * 0.44f, s * 0.22f, p)
                canvas.drawCircle(s * 0.60f, s * 0.58f, s * 0.22f, p)
            }
            "clock" -> {
                canvas.drawCircle(s * 0.50f, s * 0.50f, s * 0.32f, p)
                canvas.drawLine(s * 0.50f, s * 0.30f, s * 0.50f, s * 0.50f, p)
                canvas.drawLine(s * 0.50f, s * 0.50f, s * 0.66f, s * 0.58f, p)
            }
            "piggy" -> {
                canvas.drawOval(RectF(s * 0.16f, s * 0.32f, s * 0.82f, s * 0.74f), p)
                canvas.drawLine(s * 0.40f, s * 0.24f, s * 0.60f, s * 0.24f, p)
                canvas.drawCircle(s * 0.66f, s * 0.46f, s * 0.045f, fill)
                canvas.drawLine(s * 0.32f, s * 0.74f, s * 0.32f, s * 0.84f, p)
                canvas.drawLine(s * 0.66f, s * 0.74f, s * 0.66f, s * 0.84f, p)
            }
            "repeat" -> {
                canvas.drawRoundRect(RectF(s * 0.18f, s * 0.28f, s * 0.82f, s * 0.72f), s * 0.14f, s * 0.14f, p)
                canvas.drawLine(s * 0.70f, s * 0.18f, s * 0.82f, s * 0.28f, p)
                canvas.drawLine(s * 0.30f, s * 0.82f, s * 0.18f, s * 0.72f, p)
            }
            "chart" -> {
                canvas.drawLine(s * 0.24f, s * 0.76f, s * 0.24f, s * 0.50f, p)
                canvas.drawLine(s * 0.50f, s * 0.76f, s * 0.50f, s * 0.26f, p)
                canvas.drawLine(s * 0.76f, s * 0.76f, s * 0.76f, s * 0.40f, p)
            }
            "trend" -> {
                val path = Path().apply {
                    moveTo(s * 0.16f, s * 0.70f)
                    lineTo(s * 0.40f, s * 0.46f)
                    lineTo(s * 0.56f, s * 0.60f)
                    lineTo(s * 0.84f, s * 0.28f)
                }
                canvas.drawPath(path, p)
            }
            "sparkles" -> {
                val path = Path().apply {
                    moveTo(s * 0.50f, s * 0.14f)
                    quadTo(s * 0.54f, s * 0.46f, s * 0.86f, s * 0.50f)
                    quadTo(s * 0.54f, s * 0.54f, s * 0.50f, s * 0.86f)
                    quadTo(s * 0.46f, s * 0.54f, s * 0.14f, s * 0.50f)
                    quadTo(s * 0.46f, s * 0.46f, s * 0.50f, s * 0.14f)
                    close()
                }
                canvas.drawPath(path, p)
            }
            "check_square" -> {
                canvas.drawRoundRect(RectF(s * 0.18f, s * 0.18f, s * 0.82f, s * 0.82f), s * 0.12f, s * 0.12f, p)
                val path = Path().apply {
                    moveTo(s * 0.34f, s * 0.52f)
                    lineTo(s * 0.46f, s * 0.64f)
                    lineTo(s * 0.68f, s * 0.38f)
                }
                canvas.drawPath(path, p)
            }
            "shield" -> {
                val path = Path().apply {
                    moveTo(s * 0.50f, s * 0.16f)
                    lineTo(s * 0.80f, s * 0.28f)
                    lineTo(s * 0.74f, s * 0.62f)
                    quadTo(s * 0.66f, s * 0.76f, s * 0.50f, s * 0.84f)
                    quadTo(s * 0.34f, s * 0.76f, s * 0.26f, s * 0.62f)
                    lineTo(s * 0.20f, s * 0.28f)
                    close()
                }
                canvas.drawPath(path, p)
            }
            "grid" -> {
                canvas.drawRoundRect(RectF(s * 0.18f, s * 0.18f, s * 0.44f, s * 0.44f), s * 0.06f, s * 0.06f, p)
                canvas.drawRoundRect(RectF(s * 0.56f, s * 0.18f, s * 0.82f, s * 0.44f), s * 0.06f, s * 0.06f, p)
                canvas.drawRoundRect(RectF(s * 0.18f, s * 0.56f, s * 0.44f, s * 0.82f), s * 0.06f, s * 0.06f, p)
                canvas.drawRoundRect(RectF(s * 0.56f, s * 0.56f, s * 0.82f, s * 0.82f), s * 0.06f, s * 0.06f, p)
            }
            else -> {
                canvas.drawCircle(s * 0.50f, s * 0.50f, s * 0.28f, p)
                canvas.drawCircle(s * 0.50f, s * 0.50f, s * 0.06f, fill)
            }
        }
        return bitmap
    }
}
