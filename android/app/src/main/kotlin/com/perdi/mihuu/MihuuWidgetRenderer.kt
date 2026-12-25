package com.perdi.mihuu

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.text.TextPaint
import android.text.TextUtils
import android.util.TypedValue
import java.util.concurrent.ConcurrentHashMap
import kotlin.math.abs
import kotlin.math.roundToInt

object MihuuWidgetRenderer {
    private val typefaceCache = ConcurrentHashMap<String, Typeface>()

    private fun dpToPx(context: Context, dp: Float): Float {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            dp,
            context.resources.displayMetrics
        )
    }

    private fun spToPx(context: Context, sp: Float): Float {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_SP,
            sp,
            context.resources.displayMetrics
        )
    }

    fun loadTypeface(context: Context, fontFamilyName: String, bold: Boolean = false): Typeface {
        val base = if (fontFamilyName.isBlank()) {
            Typeface.DEFAULT
        } else {
            typefaceCache.getOrPut(fontFamilyName) {
                try {
                    Typeface.createFromAsset(
                        context.assets,
                        "flutter_assets/assets/fonts/$fontFamilyName-Regular.ttf"
                    )
                } catch (_: Exception) {
                    Typeface.DEFAULT
                }
            }
        }
        return if (bold) Typeface.create(base, Typeface.BOLD) else base
    }

    fun withAlpha(color: Int, opacity: Float): Int {
        val a = (opacity.coerceIn(0f, 1f) * 255f).roundToInt()
        return Color.argb(a, Color.red(color), Color.green(color), Color.blue(color))
    }

    /** Returns a high-contrast foreground color (dark slate or white) for any solid fill. */
    fun contrastingForeground(backgroundColor: Int): Int {
        val r = Color.red(backgroundColor) / 255.0
        val g = Color.green(backgroundColor) / 255.0
        val b = Color.blue(backgroundColor) / 255.0
        val luminance = 0.2126 * r + 0.7152 * g + 0.0722 * b
        return if (luminance > 0.56) Color.parseColor("#1B1E2E") else Color.WHITE
    }

    /** Returns a readable soft-pill text color against the widget's card background. */
    fun softPillForeground(accentColor: Int, cardBackgroundColor: Int): Int {
        val rBg = Color.red(cardBackgroundColor) / 255.0
        val gBg = Color.green(cardBackgroundColor) / 255.0
        val bBg = Color.blue(cardBackgroundColor) / 255.0
        val bgLum = 0.2126 * rBg + 0.7152 * gBg + 0.0722 * bBg

        val rAc = Color.red(accentColor) / 255.0
        val gAc = Color.green(accentColor) / 255.0
        val bAc = Color.blue(accentColor) / 255.0
        val acLum = 0.2126 * rAc + 0.7152 * gAc + 0.0722 * bAc

        // Ensure enough separation between text and card background for light-on-light or dark-on-dark presets
        return if (abs(bgLum - acLum) < 0.25) {
            if (bgLum > 0.5) Color.parseColor("#2A2426") else Color.parseColor("#F5F5F7")
        } else {
            accentColor
        }
    }

    fun renderCardBackground(
        context: Context,
        config: MihuuWidgetConfigData,
        widthPx: Int = 560,
        heightPx: Int = 280,
    ): Bitmap {
        val safeW = widthPx.coerceIn(180, 900)
        val safeH = heightPx.coerceIn(140, 560)
        val bitmap = Bitmap.createBitmap(safeW, safeH, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val strokePx = if (config.showBorder) dpToPx(context, 1.2f) else 0f
        val halfStroke = strokePx / 2f
        val rect = RectF(halfStroke, halfStroke, safeW - halfStroke, safeH - halfStroke)
        val radius = dpToPx(context, config.cornerRadiusDp)
            .coerceAtMost(minOf(safeW, safeH) * 0.36f)

        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
            color = withAlpha(config.backgroundColor, config.widgetOpacity)
        }
        canvas.drawRoundRect(rect, radius, radius, fillPaint)

        if (config.showBorder) {
            val borderColor = withAlpha(config.textColor, 0.16f)
            val borderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = strokePx
                color = borderColor
            }
            canvas.drawRoundRect(rect, radius, radius, borderPaint)
        }
        return bitmap
    }

    fun renderPillBackground(
        context: Context,
        fillColor: Int,
        alphaRatio: Float,
        radiusDp: Float,
        widthPx: Int = 220,
        heightPx: Int = 64,
        strokeColor: Int = Color.TRANSPARENT,
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val strokePx = if (Color.alpha(strokeColor) > 0) 2.2f else 0f
        val half = strokePx / 2f
        val rect = RectF(half, half, widthPx - half, heightPx - half)
        val radius = dpToPx(context, radiusDp).coerceAtMost(minOf(widthPx, heightPx) / 2f)
        val combinedAlpha = (Color.alpha(fillColor) / 255f) * alphaRatio.coerceIn(0f, 1f)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
            color = withAlpha(fillColor, combinedAlpha)
        }
        canvas.drawRoundRect(rect, radius, radius, paint)

        if (strokePx > 0f) {
            val borderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = strokePx
                color = strokeColor
            }
            canvas.drawRoundRect(rect, radius, radius, borderPaint)
        }
        return bitmap
    }

    fun renderProgressBar(
        widthPx: Int = 320,
        heightPx: Int = 14,
        ratio: Float,
        trackColor: Int,
        fillColor: Int,
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val radius = heightPx / 2f
        val trackRect = RectF(0f, 0f, widthPx.toFloat(), heightPx.toFloat())
        val trackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = trackColor }
        canvas.drawRoundRect(trackRect, radius, radius, trackPaint)

        val clamped = ratio.coerceIn(0f, 1f)
        if (clamped > 0.02f) {
            val fillWidth = (widthPx * clamped).coerceAtLeast(heightPx.toFloat())
            val fillRect = RectF(0f, 0f, fillWidth, heightPx.toFloat())
            val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = fillColor }
            canvas.drawRoundRect(fillRect, radius, radius, fillPaint)
        }
        return bitmap
    }

    fun renderTextBitmap(
        context: Context,
        text: String,
        fontFamilyName: String,
        textSizeSp: Float,
        color: Int,
        bold: Boolean = false,
        maxWidthPx: Int = 520,
    ): Bitmap {
        val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            this.textSize = spToPx(context, textSizeSp)
            this.typeface = loadTypeface(context, fontFamilyName, bold)
        }
        val ellipsized = TextUtils.ellipsize(
            text,
            paint,
            maxWidthPx.toFloat(),
            TextUtils.TruncateAt.END
        ).toString()
        val textWidth = paint.measureText(ellipsized).roundToInt().coerceIn(8, maxWidthPx)
        val fm = paint.fontMetrics
        val height = (abs(fm.ascent) + fm.descent + 4f).roundToInt().coerceAtLeast(16)
        val bitmap = Bitmap.createBitmap(textWidth + 4, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        canvas.drawText(ellipsized, 2f, -fm.ascent + 2f, paint)
        return bitmap
    }

    fun renderCharacterFrame(
        config: MihuuWidgetConfigData,
        frameIndex: Int,
        isHappy: Boolean,
        widthPx: Int = 120,
        heightPx: Int = 104,
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val alphaInt = (config.characterOpacity.coerceIn(0.2f, 1.0f) * 255f).roundToInt()
        val saveCount = canvas.saveLayerAlpha(0f, 0f, widthPx.toFloat(), heightPx.toFloat(), alphaInt)

        val w = widthPx.toFloat()
        val h = heightPx.toFloat()
        val cx = w * 0.5f

        val (bobY, tiltDeg, blink) = when (frameIndex % 4) {
            0 -> Triple(0f, 0f, false)
            1 -> Triple(-h * 0.04f, -3.5f, false)
            2 -> Triple(-h * 0.01f, 0f, true)
            else -> Triple(h * 0.02f, 3.5f, false)
        }

        val (furMain, furShade, earInner, outline, eyeColor, blush, nose, accent) = when (config.character) {
            "moonCat" -> CharacterPalette(
                Color.parseColor("#4F598B"),
                Color.parseColor("#3B436F"),
                Color.parseColor("#ECC974"),
                Color.parseColor("#292F52"),
                Color.parseColor("#F5CE6A"),
                Color.parseColor("#9F8CE8"),
                Color.parseColor("#F0C66B"),
                Color.parseColor("#EEC968"),
            )
            "strawberryCat" -> CharacterPalette(
                Color.parseColor("#FFF8FA"),
                Color.parseColor("#FFCEDC"),
                Color.parseColor("#FFA9C2"),
                Color.parseColor("#6B3948"),
                Color.parseColor("#421F2A"),
                Color.parseColor("#FF88AA"),
                Color.parseColor("#EF6489"),
                Color.parseColor("#FF5E84"),
            )
            "bear" -> CharacterPalette(
                Color.parseColor("#D0915D"),
                Color.parseColor("#B67644"),
                Color.parseColor("#F9E4C8"),
                Color.parseColor("#52321D"),
                Color.parseColor("#382012"),
                Color.parseColor("#F5A396"),
                Color.parseColor("#4B2B18"),
                Color.parseColor("#F5B841"),
            )
            else -> CharacterPalette(
                Color.parseColor("#FFFCF7"),
                Color.parseColor("#F4D0B5"),
                Color.parseColor("#FFC1CF"),
                Color.parseColor("#5D403D"),
                Color.parseColor("#3E2623"),
                Color.parseColor("#FFA8BB"),
                Color.parseColor("#E68399"),
                Color.parseColor("#E4849B"),
            )
        }

        val headRx = w * 0.34f
        val headRy = h * 0.33f
        val cy = h * 0.58f + bobY
        val strokeW = (w * 0.032f).coerceIn(2.0f, 4.0f)

        val outlinePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = outline
            style = Paint.Style.STROKE
            strokeWidth = strokeW
            strokeCap = Paint.Cap.ROUND
            strokeJoin = Paint.Join.ROUND
        }
        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = furMain }
        val innerEarPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = earInner }

        canvas.save()
        canvas.translate(cx, cy)
        canvas.rotate(tiltDeg)

        // Ears
        if (config.character == "bear") {
            for (side in listOf(-1f, 1f)) {
                val earX = side * headRx * 0.68f
                val earY = -headRy * 0.72f
                canvas.drawCircle(earX, earY, headRx * 0.32f, fillPaint)
                canvas.drawCircle(earX, earY, headRx * 0.17f, innerEarPaint)
                canvas.drawCircle(earX, earY, headRx * 0.32f, outlinePaint)
            }
        } else {
            for (side in listOf(-1f, 1f)) {
                val earPath = Path().apply {
                    moveTo(side * headRx * 0.24f, -headRy * 0.74f)
                    quadTo(side * headRx * 0.78f, -headRy * 1.48f, side * headRx * 0.90f, -headRy * 0.42f)
                    close()
                }
                canvas.drawPath(earPath, fillPaint)
                canvas.drawPath(earPath, outlinePaint)

                val innerPath = Path().apply {
                    moveTo(side * headRx * 0.40f, -headRy * 0.72f)
                    quadTo(side * headRx * 0.72f, -headRy * 1.20f, side * headRx * 0.78f, -headRy * 0.52f)
                    close()
                }
                canvas.drawPath(innerPath, innerEarPaint)
            }
        }

        // Head
        val headRect = RectF(-headRx, -headRy, headRx, headRy)
        canvas.drawOval(headRect, fillPaint)

        // Subtle shade / forehead mark
        val shadePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = withAlpha(furShade, 0.55f) }
        if (config.character == "pastelCat") {
            canvas.drawOval(
                RectF(headRx * 0.05f, -headRy * 0.92f, headRx * 0.88f, -headRy * 0.10f),
                shadePaint
            )
        } else if (config.character == "bear") {
            val muzzlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = earInner }
            canvas.drawOval(
                RectF(-headRx * 0.36f, headRy * 0.02f, headRx * 0.36f, headRy * 0.52f),
                muzzlePaint
            )
        }

        canvas.drawOval(headRect, outlinePaint)

        // Accessories
        val accentPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = accent }
        when (config.character) {
            "pastelCat" -> {
                val bx = -headRx * 0.50f
                val by = -headRy * 0.70f
                canvas.drawCircle(bx - 7f, by, 7f, accentPaint)
                canvas.drawCircle(bx + 7f, by, 7f, accentPaint)
                canvas.drawCircle(bx, by, 4f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = earInner })
            }
            "moonCat" -> {
                canvas.drawCircle(0f, -headRy * 0.48f, 6f, accentPaint)
                canvas.drawCircle(2.5f, -headRy * 0.50f, 4.8f, fillPaint)
            }
            "strawberryCat" -> {
                canvas.drawCircle(headRx * 0.42f, -headRy * 0.72f, 6.5f, accentPaint)
            }
        }

        // Cheeks
        val blushPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = withAlpha(blush, 0.62f) }
        canvas.drawOval(
            RectF(-headRx * 0.72f, headRy * 0.08f, -headRx * 0.38f, headRy * 0.32f),
            blushPaint
        )
        canvas.drawOval(
            RectF(headRx * 0.38f, headRy * 0.08f, headRx * 0.72f, headRy * 0.32f),
            blushPaint
        )

        // Eyes
        val eyePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = eyeColor
            style = Paint.Style.FILL
        }
        val eyeStroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = eyeColor
            style = Paint.Style.STROKE
            strokeWidth = strokeW * 0.9f
            strokeCap = Paint.Cap.ROUND
        }
        for (side in listOf(-1f, 1f)) {
            val ex = side * headRx * 0.34f
            val ey = -headRy * 0.02f
            if (isHappy) {
                val arc = Path().apply {
                    moveTo(ex - 6f, ey + 2f)
                    quadTo(ex, ey - 7f, ex + 6f, ey + 2f)
                }
                canvas.drawPath(arc, eyeStroke)
            } else if (blink) {
                canvas.drawLine(ex - 6f, ey, ex + 6f, ey, eyeStroke)
            } else {
                canvas.drawCircle(ex, ey, 5.2f, eyePaint)
                canvas.drawCircle(ex - 1.6f, ey - 1.8f, 1.8f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE })
            }
        }

        // Nose & mouth
        val nosePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = nose }
        canvas.drawOval(RectF(-4.5f, headRy * 0.14f, 4.5f, headRy * 0.25f), nosePaint)

        val mouthPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = outline
            style = Paint.Style.STROKE
            strokeWidth = strokeW * 0.65f
            strokeCap = Paint.Cap.ROUND
        }
        val mouth = Path().apply {
            moveTo(-7f, headRy * 0.33f)
            quadTo(-3.5f, headRy * 0.43f, 0f, headRy * 0.30f)
            quadTo(3.5f, headRy * 0.43f, 7f, headRy * 0.33f)
        }
        canvas.drawPath(mouth, mouthPaint)

        // Happy sparkle
        if (isHappy) {
            val sparkPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = accent }
            canvas.drawCircle(headRx * 0.92f, -headRy * 0.72f, 4.5f, sparkPaint)
            canvas.drawCircle(-headRx * 0.92f, -headRy * 0.60f, 3.5f, sparkPaint)
        }

        canvas.restore()

        // Tiny paws resting at bottom rim
        val pawY = h - strokeW * 1.4f
        for (side in listOf(-1f, 1f)) {
            val px = cx + side * headRx * 0.42f
            canvas.drawOval(RectF(px - 8f, pawY - 6f, px + 8f, pawY + 5f), fillPaint)
            canvas.drawOval(RectF(px - 8f, pawY - 6f, px + 8f, pawY + 5f), outlinePaint)
        }

        canvas.restoreToCount(saveCount)
        return bitmap
    }

    private data class CharacterPalette(
        val furMain: Int,
        val furShade: Int,
        val earInner: Int,
        val outline: Int,
        val eyeColor: Int,
        val blush: Int,
        val nose: Int,
        val accent: Int,
    )
}
