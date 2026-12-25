package com.perdi.mihuu

import android.content.Context
import android.graphics.Color
import org.json.JSONArray
import org.json.JSONObject
import java.text.NumberFormat
import java.util.Locale
import java.util.UUID

data class MihuuWidgetConfigData(
    val characterEnabled: Boolean = true,
    val character: String = "pastelCat",
    val characterPosition: String = "topRight",
    val characterAnimated: Boolean = true,
    val characterOpacity: Float = 1.0f,
    val widgetOpacity: Float = 0.95f,
    val cornerRadiusDp: Float = 22.0f,
    val fontFamilyName: String = "PlusJakartaSans",
    val backgroundColor: Int = Color.parseColor("#FFFDFB"),
    val textColor: Int = Color.parseColor("#2A2426"),
    val accentColor: Int = Color.parseColor("#B84B68"),
    val mode: String = "balanceSummary",
    val primaryAction: String = "quickLog1",
    val secondaryAction: String = "togglePrivacy",
    val quickPreset1Label: String = "Kopi",
    val quickPreset1Amount: Long = 15000L,
    val quickPreset2Label: String = "Makan",
    val quickPreset2Amount: Long = 25000L,
    val showIncomeExpenseRow: Boolean = true,
    val showBorder: Boolean = true,
)

data class MihuuWidgetSnapshot(
    val balance: Long,
    val balanceText: String,
    val incomeText: String,
    val expenseText: String,
    val todayExpense: Long,
    val todayExpenseText: String,
    val hidden: Boolean,
    val counterDraftAmount: Long,
    val lastStatusMessage: String,
    val lastStatusTimestamp: Long,
    val happyUntilMs: Long,
    val petMessage: String,
    val pendingCount: Int,
)

object MihuuWidgetConfig {
    const val PREFS_NAME = "mihuu_home_widget_prefs"
    const val KEY_BALANCE_TEXT = "balance_text"
    const val KEY_BALANCE_LONG = "balance_long"
    const val KEY_INCOME_TEXT = "income_text"
    const val KEY_EXPENSE_TEXT = "expense_text"
    const val KEY_TODAY_EXPENSE_LONG = "today_expense_long"
    const val KEY_TODAY_EXPENSE_TEXT = "today_expense_text"
    const val KEY_HIDDEN = "balance_hidden"

    private const val KEY_CHAR_ENABLED = "cfg_char_enabled"
    private const val KEY_CHAR = "cfg_char"
    private const val KEY_CHAR_POS = "cfg_char_pos"
    private const val KEY_CHAR_ANIMATED = "cfg_char_animated"
    private const val KEY_CHAR_OPACITY = "cfg_char_opacity"
    private const val KEY_WIDGET_OPACITY = "cfg_widget_opacity"
    private const val KEY_CORNER_RADIUS = "cfg_corner_radius"
    private const val KEY_FONT_FAMILY = "cfg_font_family"
    private const val KEY_BG_COLOR = "cfg_bg_color"
    private const val KEY_TEXT_COLOR = "cfg_text_color"
    private const val KEY_ACCENT_COLOR = "cfg_accent_color"
    private const val KEY_MODE = "cfg_mode"
    private const val KEY_PRIMARY_ACTION = "cfg_primary_action"
    private const val KEY_SECONDARY_ACTION = "cfg_secondary_action"
    private const val KEY_PRESET_1_LABEL = "cfg_preset_1_label"
    private const val KEY_PRESET_1_AMOUNT = "cfg_preset_1_amount"
    private const val KEY_PRESET_2_LABEL = "cfg_preset_2_label"
    private const val KEY_PRESET_2_AMOUNT = "cfg_preset_2_amount"
    private const val KEY_SHOW_IO_ROW = "cfg_show_io_row"
    private const val KEY_SHOW_BORDER = "cfg_show_border"

    private const val KEY_COUNTER_DRAFT = "state_counter_draft"
    private const val KEY_LAST_STATUS = "state_last_status"
    private const val KEY_LAST_STATUS_TS = "state_last_status_ts"
    private const val KEY_HAPPY_UNTIL = "state_happy_until"
    private const val KEY_PET_MESSAGE = "state_pet_message"
    private const val KEY_PENDING_JSON = "pending_transactions_json"

    private val MODES = listOf("balanceSummary", "quickExpense", "dailyTracker", "quickCounter")
    private val PET_MESSAGES = listOf("Meow! Semangat!", "Hemat yuk~", "Mantap!", "Halo lagi!")

    fun loadConfig(context: Context): MihuuWidgetConfigData {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return MihuuWidgetConfigData(
            characterEnabled = prefs.getBoolean(KEY_CHAR_ENABLED, true),
            character = prefs.getString(KEY_CHAR, "pastelCat") ?: "pastelCat",
            characterPosition = prefs.getString(KEY_CHAR_POS, "topRight") ?: "topRight",
            characterAnimated = prefs.getBoolean(KEY_CHAR_ANIMATED, true),
            characterOpacity = prefs.getFloat(KEY_CHAR_OPACITY, 1.0f).coerceIn(0.2f, 1.0f),
            widgetOpacity = prefs.getFloat(KEY_WIDGET_OPACITY, 0.95f).coerceIn(0.15f, 1.0f),
            cornerRadiusDp = prefs.getFloat(KEY_CORNER_RADIUS, 22.0f).coerceIn(0.0f, 36.0f),
            fontFamilyName = prefs.getString(KEY_FONT_FAMILY, "PlusJakartaSans") ?: "PlusJakartaSans",
            backgroundColor = prefs.getInt(KEY_BG_COLOR, Color.parseColor("#FFFDFB")),
            textColor = prefs.getInt(KEY_TEXT_COLOR, Color.parseColor("#2A2426")),
            accentColor = prefs.getInt(KEY_ACCENT_COLOR, Color.parseColor("#B84B68")),
            mode = prefs.getString(KEY_MODE, "balanceSummary") ?: "balanceSummary",
            primaryAction = prefs.getString(KEY_PRIMARY_ACTION, "quickLog1") ?: "quickLog1",
            secondaryAction = prefs.getString(KEY_SECONDARY_ACTION, "togglePrivacy") ?: "togglePrivacy",
            quickPreset1Label = prefs.getString(KEY_PRESET_1_LABEL, "Kopi") ?: "Kopi",
            quickPreset1Amount = prefs.getLong(KEY_PRESET_1_AMOUNT, 15000L).coerceAtLeast(100L),
            quickPreset2Label = prefs.getString(KEY_PRESET_2_LABEL, "Makan") ?: "Makan",
            quickPreset2Amount = prefs.getLong(KEY_PRESET_2_AMOUNT, 25000L).coerceAtLeast(100L),
            showIncomeExpenseRow = prefs.getBoolean(KEY_SHOW_IO_ROW, true),
            showBorder = prefs.getBoolean(KEY_SHOW_BORDER, true),
        )
    }

    fun saveConfigFromMap(context: Context, args: Map<*, *>) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val editor = prefs.edit()
        (args["characterEnabled"] as? Boolean)?.let { editor.putBoolean(KEY_CHAR_ENABLED, it) }
        (args["character"] as? String)?.let { editor.putString(KEY_CHAR, it) }
        (args["characterPosition"] as? String)?.let { editor.putString(KEY_CHAR_POS, it) }
        (args["characterAnimated"] as? Boolean)?.let { editor.putBoolean(KEY_CHAR_ANIMATED, it) }
        (args["characterOpacity"] as? Number)?.let {
            editor.putFloat(KEY_CHAR_OPACITY, it.toFloat().coerceIn(0.2f, 1.0f))
        }
        (args["widgetOpacity"] as? Number)?.let {
            editor.putFloat(KEY_WIDGET_OPACITY, it.toFloat().coerceIn(0.15f, 1.0f))
        }
        (args["cornerRadius"] as? Number)?.let {
            editor.putFloat(KEY_CORNER_RADIUS, it.toFloat().coerceIn(0.0f, 36.0f))
        }
        (args["fontFamilyName"] as? String)?.let { editor.putString(KEY_FONT_FAMILY, it) }
        (args["backgroundColorValue"] as? Number)?.let { editor.putInt(KEY_BG_COLOR, it.toInt()) }
        (args["textColorValue"] as? Number)?.let { editor.putInt(KEY_TEXT_COLOR, it.toInt()) }
        (args["accentColorValue"] as? Number)?.let { editor.putInt(KEY_ACCENT_COLOR, it.toInt()) }
        (args["mode"] as? String)?.let { editor.putString(KEY_MODE, it) }
        (args["primaryAction"] as? String)?.let { editor.putString(KEY_PRIMARY_ACTION, it) }
        (args["secondaryAction"] as? String)?.let { editor.putString(KEY_SECONDARY_ACTION, it) }
        (args["quickPreset1Label"] as? String)?.let {
            if (it.isNotBlank()) editor.putString(KEY_PRESET_1_LABEL, it.trim())
        }
        (args["quickPreset1Amount"] as? Number)?.let {
            editor.putLong(KEY_PRESET_1_AMOUNT, it.toLong().coerceAtLeast(100L))
        }
        (args["quickPreset2Label"] as? String)?.let {
            if (it.isNotBlank()) editor.putString(KEY_PRESET_2_LABEL, it.trim())
        }
        (args["quickPreset2Amount"] as? Number)?.let {
            editor.putLong(KEY_PRESET_2_AMOUNT, it.toLong().coerceAtLeast(100L))
        }
        (args["showIncomeExpenseRow"] as? Boolean)?.let { editor.putBoolean(KEY_SHOW_IO_ROW, it) }
        (args["showBorder"] as? Boolean)?.let { editor.putBoolean(KEY_SHOW_BORDER, it) }
        editor.apply()
    }

    fun loadSnapshot(context: Context): MihuuWidgetSnapshot {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val pendingRaw = prefs.getString(KEY_PENDING_JSON, "[]") ?: "[]"
        val pendingCount = try {
            JSONArray(pendingRaw).length()
        } catch (_: Exception) {
            0
        }
        val balanceLong = prefs.getLong(KEY_BALANCE_LONG, 0L)
        val todayLong = prefs.getLong(KEY_TODAY_EXPENSE_LONG, 0L)
        return MihuuWidgetSnapshot(
            balance = balanceLong,
            balanceText = prefs.getString(KEY_BALANCE_TEXT, formatRupiah(balanceLong)) ?: formatRupiah(balanceLong),
            incomeText = prefs.getString(KEY_INCOME_TEXT, "Rp0") ?: "Rp0",
            expenseText = prefs.getString(KEY_EXPENSE_TEXT, "Rp0") ?: "Rp0",
            todayExpense = todayLong,
            todayExpenseText = prefs.getString(KEY_TODAY_EXPENSE_TEXT, formatRupiah(todayLong)) ?: formatRupiah(todayLong),
            hidden = prefs.getBoolean(KEY_HIDDEN, false),
            counterDraftAmount = prefs.getLong(KEY_COUNTER_DRAFT, 15000L).coerceAtLeast(0L),
            lastStatusMessage = prefs.getString(KEY_LAST_STATUS, "") ?: "",
            lastStatusTimestamp = prefs.getLong(KEY_LAST_STATUS_TS, 0L),
            happyUntilMs = prefs.getLong(KEY_HAPPY_UNTIL, 0L),
            petMessage = prefs.getString(KEY_PET_MESSAGE, "") ?: "",
            pendingCount = pendingCount,
        )
    }

    fun togglePrivacy(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val current = prefs.getBoolean(KEY_HIDDEN, false)
        prefs.edit().putBoolean(KEY_HIDDEN, !current).apply()
    }

    fun cycleMode(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val current = prefs.getString(KEY_MODE, "balanceSummary") ?: "balanceSummary"
        val idx = MODES.indexOf(current).let { if (it < 0) 0 else it }
        val next = MODES[(idx + 1) % MODES.size]
        prefs.edit()
            .putString(KEY_MODE, next)
            .putString(KEY_LAST_STATUS, "Mode diganti")
            .putLong(KEY_LAST_STATUS_TS, System.currentTimeMillis())
            .apply()
    }

    fun triggerPetReaction(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        val msg = PET_MESSAGES[((now / 700L) % PET_MESSAGES.size).toInt().coerceIn(0, PET_MESSAGES.lastIndex)]
        prefs.edit()
            .putLong(KEY_HAPPY_UNTIL, now + 2600L)
            .putString(KEY_PET_MESSAGE, msg)
            .putString(KEY_LAST_STATUS, msg)
            .putLong(KEY_LAST_STATUS_TS, now)
            .apply()
    }

    fun adjustCounter(context: Context, delta: Long) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val current = prefs.getLong(KEY_COUNTER_DRAFT, 15000L)
        val next = (current + delta).coerceIn(0L, 50_000_000L)
        prefs.edit().putLong(KEY_COUNTER_DRAFT, next).apply()
    }

    fun recordQuickExpense(context: Context, title: String, amount: Long) {
        if (amount <= 0L) return
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val rawQueue = prefs.getString(KEY_PENDING_JSON, "[]") ?: "[]"
        val queue = try {
            JSONArray(rawQueue)
        } catch (_: Exception) {
            JSONArray()
        }
        val entry = JSONObject().apply {
            put("id", UUID.randomUUID().toString())
            put("title", title.ifBlank { "Catatan Widget" })
            put("amount", amount)
            put("isIncome", false)
            put("occurredAtUtc", System.currentTimeMillis())
        }
        queue.put(entry)

        val newBalance = prefs.getLong(KEY_BALANCE_LONG, 0L) - amount
        val newToday = prefs.getLong(KEY_TODAY_EXPENSE_LONG, 0L) + amount
        val now = System.currentTimeMillis()
        prefs.edit()
            .putString(KEY_PENDING_JSON, queue.toString())
            .putLong(KEY_BALANCE_LONG, newBalance)
            .putString(KEY_BALANCE_TEXT, formatRupiah(newBalance))
            .putLong(KEY_TODAY_EXPENSE_LONG, newToday)
            .putString(KEY_TODAY_EXPENSE_TEXT, formatRupiah(newToday))
            .putString(KEY_LAST_STATUS, "Tercatat: $title ${formatShortRupiah(amount)}")
            .putLong(KEY_LAST_STATUS_TS, now)
            .putLong(KEY_HAPPY_UNTIL, now + 2200L)
            .apply()
    }

    fun undoLastPending(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val rawQueue = prefs.getString(KEY_PENDING_JSON, "[]") ?: "[]"
        val queue = try {
            JSONArray(rawQueue)
        } catch (_: Exception) {
            return
        }
        if (queue.length() == 0) {
            prefs.edit()
                .putString(KEY_LAST_STATUS, "Belum ada yang dibatalkan")
                .putLong(KEY_LAST_STATUS_TS, System.currentTimeMillis())
                .apply()
            return
        }
        val last = queue.optJSONObject(queue.length() - 1) ?: return
        val amount = last.optLong("amount", 0L)
        val title = last.optString("title", "Catatan")
        val updated = JSONArray()
        for (i in 0 until queue.length() - 1) {
            updated.put(queue.get(i))
        }
        val newBalance = prefs.getLong(KEY_BALANCE_LONG, 0L) + amount
        val newToday = (prefs.getLong(KEY_TODAY_EXPENSE_LONG, 0L) - amount).coerceAtLeast(0L)
        prefs.edit()
            .putString(KEY_PENDING_JSON, updated.toString())
            .putLong(KEY_BALANCE_LONG, newBalance)
            .putString(KEY_BALANCE_TEXT, formatRupiah(newBalance))
            .putLong(KEY_TODAY_EXPENSE_LONG, newToday)
            .putString(KEY_TODAY_EXPENSE_TEXT, formatRupiah(newToday))
            .putString(KEY_LAST_STATUS, "Dibatalkan: $title")
            .putLong(KEY_LAST_STATUS_TS, System.currentTimeMillis())
            .apply()
    }

    fun consumePendingJson(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_PENDING_JSON, "[]") ?: "[]"
        if (raw != "[]") {
            prefs.edit().putString(KEY_PENDING_JSON, "[]").apply()
        }
        return raw
    }

    fun formatRupiah(amount: Long): String {
        val formatter = NumberFormat.getIntegerInstance(Locale.forLanguageTag("id-ID"))
        return if (amount < 0) {
            "-Rp${formatter.format(-amount)}"
        } else {
            "Rp${formatter.format(amount)}"
        }
    }

    fun formatShortRupiah(amount: Long): String {
        return when {
            amount >= 1_000_000L -> "${amount / 1_000_000L}jt"
            amount >= 1_000L -> "${amount / 1_000L}rb"
            else -> amount.toString()
        }
    }
}
