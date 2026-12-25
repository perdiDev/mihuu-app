package com.perdi.mihuu

import android.content.Context
import android.graphics.Color
import org.json.JSONArray
import org.json.JSONObject

data class ShortcutItemSpec(
    val id: String,
    val label: String,
    val shortLabel: String,
    val iconKey: String,
    val launchAction: String,
)

data class ShortcutWidgetData(
    val kind: String,
    val displayTitle: String,
    val useGlobalStyle: Boolean,
    val slotIds: List<String>,
    val showHeader: Boolean,
    val showLabels: Boolean,
    val buttonStyle: String,
    val customStyle: MihuuWidgetConfigData,
) {
    fun resolveStyle(globalStyle: MihuuWidgetConfigData): MihuuWidgetConfigData {
        return if (useGlobalStyle) globalStyle else customStyle
    }
}

object MihuuShortcutWidgetConfig {
    const val KIND_DAILY = "dailyActions"
    const val KIND_SHOPPING = "shoppingTools"
    const val KIND_GUARD = "walletGuard"
    const val KIND_CORNER = "mihuuCorner"

    private const val KEY_SHORTCUT_CONFIGS_JSON = "cfg_shortcut_widgets_json"

    val ALL_KINDS = listOf(KIND_DAILY, KIND_SHOPPING, KIND_GUARD, KIND_CORNER)

    private val CATALOG: List<ShortcutItemSpec> = listOf(
        ShortcutItemSpec("add_transaction", "Catat Transaksi", "Catat", "plus", "add_transaction"),
        ShortcutItemSpec("scan_receipt", "Scan Struk", "Scan", "camera", "scan_receipt"),
        ShortcutItemSpec("multi_receipt", "Scan Struk Banyak", "Multi Scan", "layers", "route:/scan-struk-banyak"),
        ShortcutItemSpec("quick_inbox", "Antrean Cepat", "Antrean", "inbox", "route:/antrean"),
        ShortcutItemSpec("templates", "Template", "Template", "copy", "route:/template"),
        ShortcutItemSpec("shopping_list", "Daftar Belanja", "Belanja", "cart", "route:/daftar-belanja"),
        ShortcutItemSpec("promo_calculator", "Kalkulator Promo", "Promo", "percent", "route:/kalkulator-promo"),
        ShortcutItemSpec("price_book", "Buku Harga", "Harga", "tag", "route:/buku-harga"),
        ShortcutItemSpec("cash_counter", "Hitung Uang", "Hitung", "coins", "route:/hitung-uang"),
        ShortcutItemSpec("cooling_off", "Tahan Beli", "Tahan", "clock", "route:/tahan-beli"),
        ShortcutItemSpec("savings", "Tabungan", "Tabungan", "piggy", "route:/tabungan"),
        ShortcutItemSpec("subscriptions", "Langganan", "Langganan", "repeat", "route:/langganan"),
        ShortcutItemSpec("recurring", "Transaksi Berulang", "Berulang", "calendar", "route:/berulang"),
        ShortcutItemSpec("reconcile", "Cek Selisih", "Selisih", "check_square", "route:/cek-selisih"),
        ShortcutItemSpec("arisan", "Arisan", "Arisan", "users", "route:/arisan"),
        ShortcutItemSpec("warranty", "Garansi", "Garansi", "shield", "route:/garansi"),
        ShortcutItemSpec("weekly_report", "Rapor Mingguan", "Rapor", "chart", "route:/rapor-mingguan"),
        ShortcutItemSpec("analytics", "Analitik", "Analitik", "trend", "route:/analytics"),
        ShortcutItemSpec("wrapped", "Mihuu Wrapped", "Wrapped", "sparkles", "route:/wrapped"),
        ShortcutItemSpec("worth_it", "Worth It?", "Worth It", "scale", "route:/worth-it"),
        ShortcutItemSpec("coin_flip", "Coin Flip", "Putuskan", "compass", "route:/coin-flip"),
        ShortcutItemSpec("feature_hub", "Pusat Fitur", "Semua", "grid", "route:/fitur"),
    )

    private val CATALOG_MAP: Map<String, ShortcutItemSpec> = CATALOG.associateBy { it.id }

    fun itemById(id: String): ShortcutItemSpec = CATALOG_MAP[id] ?: CATALOG.first()

    fun defaultTitle(kind: String): String = when (kind) {
        KIND_DAILY -> "Aksi Harian"
        KIND_SHOPPING -> "Teman Belanja"
        KIND_GUARD -> "Jaga Dompet"
        KIND_CORNER -> "Sudut Mihuu"
        else -> "Mihuu"
    }

    fun defaultSlots(kind: String): List<String> = when (kind) {
        KIND_DAILY -> listOf("scan_receipt", "quick_inbox", "shopping_list", "add_transaction")
        KIND_SHOPPING -> listOf("promo_calculator", "price_book", "shopping_list", "cash_counter")
        KIND_GUARD -> listOf("cooling_off", "savings", "subscriptions", "reconcile")
        KIND_CORNER -> listOf("weekly_report", "analytics", "wrapped", "feature_hub")
        else -> listOf("scan_receipt", "quick_inbox", "shopping_list", "add_transaction")
    }

    fun saveAllFromMap(context: Context, args: Map<*, *>) {
        val prefs = context.getSharedPreferences(MihuuWidgetConfig.PREFS_NAME, Context.MODE_PRIVATE)
        val root = JSONObject()
        for (kind in ALL_KINDS) {
            val raw = args[kind] as? Map<*, *> ?: continue
            val obj = JSONObject()
            obj.put("kind", kind)
            obj.put("useGlobalStyle", raw["useGlobalStyle"] as? Boolean ?: true)
            obj.put("showHeader", raw["showHeader"] as? Boolean ?: (kind != KIND_DAILY))
            obj.put("showLabels", raw["showLabels"] as? Boolean ?: true)
            obj.put("buttonStyle", raw["buttonStyle"] as? String ?: "softPill")

            val slotsJson = JSONArray()
            val rawSlots = raw["slotIds"] as? List<*>
            val fallback = defaultSlots(kind)
            for (i in 0 until 4) {
                val id = (rawSlots?.getOrNull(i) as? String) ?: fallback[i]
                slotsJson.put(itemById(id).id)
            }
            obj.put("slotIds", slotsJson)

            val rawStyle = raw["customStyle"] as? Map<*, *>
            if (rawStyle != null) {
                val styleObj = JSONObject()
                (rawStyle["characterEnabled"] as? Boolean)?.let { styleObj.put("characterEnabled", it) }
                (rawStyle["character"] as? String)?.let { styleObj.put("character", it) }
                (rawStyle["characterPosition"] as? String)?.let { styleObj.put("characterPosition", it) }
                (rawStyle["characterAnimated"] as? Boolean)?.let { styleObj.put("characterAnimated", it) }
                (rawStyle["characterOpacity"] as? Number)?.let { styleObj.put("characterOpacity", it.toDouble()) }
                (rawStyle["widgetOpacity"] as? Number)?.let { styleObj.put("widgetOpacity", it.toDouble()) }
                (rawStyle["cornerRadius"] as? Number)?.let { styleObj.put("cornerRadius", it.toDouble()) }
                (rawStyle["fontFamilyName"] as? String)?.let { styleObj.put("fontFamilyName", it) }
                (rawStyle["backgroundColorValue"] as? Number)?.let { styleObj.put("backgroundColorValue", it.toInt()) }
                (rawStyle["textColorValue"] as? Number)?.let { styleObj.put("textColorValue", it.toInt()) }
                (rawStyle["accentColorValue"] as? Number)?.let { styleObj.put("accentColorValue", it.toInt()) }
                (rawStyle["showBorder"] as? Boolean)?.let { styleObj.put("showBorder", it) }
                obj.put("customStyle", styleObj)
            }
            root.put(kind, obj)
        }
        prefs.edit().putString(KEY_SHORTCUT_CONFIGS_JSON, root.toString()).apply()
    }

    fun loadForKind(context: Context, kind: String): ShortcutWidgetData {
        val prefs = context.getSharedPreferences(MihuuWidgetConfig.PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_SHORTCUT_CONFIGS_JSON, null)
        val fallbackSlots = defaultSlots(kind)
        if (raw.isNullOrBlank()) {
            return ShortcutWidgetData(
                kind = kind,
                displayTitle = defaultTitle(kind),
                useGlobalStyle = true,
                slotIds = fallbackSlots,
                showHeader = kind != KIND_DAILY,
                showLabels = true,
                buttonStyle = "softPill",
                customStyle = MihuuWidgetConfigData(),
            )
        }
        return try {
            val root = JSONObject(raw)
            val obj = root.optJSONObject(kind) ?: return ShortcutWidgetData(
                kind = kind,
                displayTitle = defaultTitle(kind),
                useGlobalStyle = true,
                slotIds = fallbackSlots,
                showHeader = kind != KIND_DAILY,
                showLabels = true,
                buttonStyle = "softPill",
                customStyle = MihuuWidgetConfigData(),
            )
            val arr = obj.optJSONArray("slotIds")
            val slots = (0 until 4).map { i ->
                val id = arr?.optString(i).takeIf { !it.isNullOrBlank() } ?: fallbackSlots[i]
                itemById(id).id
            }
            val styleObj = obj.optJSONObject("customStyle")
            val customStyle = if (styleObj != null) {
                MihuuWidgetConfigData(
                    characterEnabled = styleObj.optBoolean("characterEnabled", true),
                    character = styleObj.optString("character", "pastelCat"),
                    characterPosition = styleObj.optString("characterPosition", "topRight"),
                    characterAnimated = styleObj.optBoolean("characterAnimated", true),
                    characterOpacity = styleObj.optDouble("characterOpacity", 1.0).toFloat().coerceIn(0.2f, 1.0f),
                    widgetOpacity = styleObj.optDouble("widgetOpacity", 0.95).toFloat().coerceIn(0.15f, 1.0f),
                    cornerRadiusDp = styleObj.optDouble("cornerRadius", 22.0).toFloat().coerceIn(0.0f, 36.0f),
                    fontFamilyName = styleObj.optString("fontFamilyName", "PlusJakartaSans"),
                    backgroundColor = styleObj.optInt("backgroundColorValue", Color.parseColor("#FFFDFB")),
                    textColor = styleObj.optInt("textColorValue", Color.parseColor("#2A2426")),
                    accentColor = styleObj.optInt("accentColorValue", Color.parseColor("#B84B68")),
                    showBorder = styleObj.optBoolean("showBorder", true),
                )
            } else {
                MihuuWidgetConfigData()
            }
            ShortcutWidgetData(
                kind = kind,
                displayTitle = defaultTitle(kind),
                useGlobalStyle = obj.optBoolean("useGlobalStyle", true),
                slotIds = slots,
                showHeader = obj.optBoolean("showHeader", kind != KIND_DAILY),
                showLabels = obj.optBoolean("showLabels", true),
                buttonStyle = obj.optString("buttonStyle", "softPill"),
                customStyle = customStyle,
            )
        } catch (_: Exception) {
            ShortcutWidgetData(
                kind = kind,
                displayTitle = defaultTitle(kind),
                useGlobalStyle = true,
                slotIds = fallbackSlots,
                showHeader = kind != KIND_DAILY,
                showLabels = true,
                buttonStyle = "softPill",
                customStyle = MihuuWidgetConfigData(),
            )
        }
    }
}
