package com.perdi.mihuu

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import kotlin.concurrent.thread
import kotlin.math.PI
import kotlin.math.sin
import kotlin.math.sqrt

class MainActivity : FlutterActivity() {
    private val widgetChannelName = "com.perdi.mihuu/home_widget"
    private val soundChannelName = "com.perdi.mihuu/sound"
    private val appIconChannelName = "com.perdi.mihuu/app_icon"
    private val shareChannelName = "com.perdi.mihuu/share"
    private val shakeChannelName = "com.perdi.mihuu/shake"
    private val tiltChannelName = "com.perdi.mihuu/tilt"
    private var pendingWidgetAction: String? = null
    private var pendingSharedImagePath: String? = null
    private var sensorManager: SensorManager? = null
    private var shakeListener: SensorEventListener? = null
    private var tiltListener: SensorEventListener? = null

    private val iconAliases = mapOf(
        "minimal" to "com.perdi.mihuu.MainActivityMinimal",
        "pastel" to "com.perdi.mihuu.MainActivityPastel",
        "night" to "com.perdi.mihuu.MainActivityNight",
        "comic" to "com.perdi.mihuu.MainActivityComic",
        "cloud" to "com.perdi.mihuu.MainActivityCloud",
        "journal" to "com.perdi.mihuu.MainActivityJournal",
    )

    private fun extractLaunchAction(intent: Intent?): String? {
        val extra = intent?.getStringExtra(MihuuHomeWidgetProvider.EXTRA_WIDGET_ACTION)
        if (!extra.isNullOrEmpty()) return extra
        return when (intent?.action) {
            "com.perdi.mihuu.SHORTCUT_ADD_TRANSACTION" -> "add_transaction"
            "com.perdi.mihuu.SHORTCUT_SCAN_RECEIPT" -> "scan_receipt"
            else -> null
        }
    }

    private fun extractSharedImagePath(intent: Intent?): String? {
        if (intent?.action != Intent.ACTION_SEND) return null
        val type = intent.type ?: return null
        if (!type.startsWith("image/")) return null
        val uri: Uri? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(Intent.EXTRA_STREAM)
        }
        uri ?: return null
        return try {
            val outDir = File(cacheDir, "shared_receipts")
            if (!outDir.exists()) outDir.mkdirs()
            val outFile = File(outDir, "shared_${System.currentTimeMillis()}.jpg")
            contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(outFile).use { output ->
                    input.copyTo(output)
                }
            }
            if (outFile.exists() && outFile.length() > 0L) outFile.absolutePath else null
        } catch (_: Exception) {
            null
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingWidgetAction = extractLaunchAction(intent)
        pendingSharedImagePath = extractSharedImagePath(intent)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateConfig" -> {
                        val args = call.arguments as? Map<*, *>
                        if (args != null) {
                            MihuuWidgetConfig.saveConfigFromMap(this, args)
                            MihuuHomeWidgetProvider.refreshAll(this)
                            MihuuShortcutRenderer.refreshAllShortcutWidgets(this)
                        }
                        result.success(null)
                    }
                    "updateShortcutConfigs" -> {
                        val args = call.arguments as? Map<*, *>
                        if (args != null) {
                            MihuuShortcutWidgetConfig.saveAllFromMap(this, args)
                            MihuuShortcutRenderer.refreshAllShortcutWidgets(this)
                        }
                        result.success(null)
                    }
                    "updateWidget" -> {
                        val balanceLong = (call.argument<Number>("balance"))?.toLong()
                        val balanceText = call.argument<String>("balanceText") ?: "Rp0"
                        val incomeText = call.argument<String>("incomeText")
                        val expenseText = call.argument<String>("expenseText")
                        val todayLong = (call.argument<Number>("todayExpense"))?.toLong()
                        val todayText = call.argument<String>("todayExpenseText")
                        val hidden = call.argument<Boolean>("hidden") ?: false
                        val prefs = getSharedPreferences(
                            MihuuWidgetConfig.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        val editor = prefs.edit()
                            .putBoolean(MihuuWidgetConfig.KEY_HIDDEN, hidden)
                        if (balanceLong != null) {
                            editor.putLong(MihuuWidgetConfig.KEY_BALANCE_LONG, balanceLong)
                        }
                        if (!hidden) {
                            editor.putString(MihuuWidgetConfig.KEY_BALANCE_TEXT, balanceText)
                            incomeText?.let { editor.putString(MihuuWidgetConfig.KEY_INCOME_TEXT, it) }
                            expenseText?.let { editor.putString(MihuuWidgetConfig.KEY_EXPENSE_TEXT, it) }
                            todayLong?.let { editor.putLong(MihuuWidgetConfig.KEY_TODAY_EXPENSE_LONG, it) }
                            todayText?.let { editor.putString(MihuuWidgetConfig.KEY_TODAY_EXPENSE_TEXT, it) }
                        }
                        editor.apply()
                        MihuuHomeWidgetProvider.refreshAll(this)
                        result.success(null)
                    }
                    "consumePendingTransactions" -> {
                        result.success(MihuuWidgetConfig.consumePendingJson(this))
                    }
                    "isPinSupported" -> {
                        val supported = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val manager = android.appwidget.AppWidgetManager.getInstance(this)
                            manager.isRequestPinAppWidgetSupported
                        } else {
                            false
                        }
                        result.success(supported)
                    }
                    "requestPinWidget" -> {
                        val variant = call.argument<String>("variant") ?: "full"
                        val pinned = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val manager = android.appwidget.AppWidgetManager.getInstance(this)
                            if (manager.isRequestPinAppWidgetSupported) {
                                val target = if (variant == "compact") {
                                    ComponentName(this, MihuuCompactWidgetProvider::class.java)
                                } else {
                                    ComponentName(this, MihuuHomeWidgetProvider::class.java)
                                }
                                manager.requestPinAppWidget(target, null, null)
                            } else {
                                false
                            }
                        } else {
                            false
                        }
                        result.success(pinned)
                    }
                    "requestPinShortcutWidget" -> {
                        val kind = call.argument<String>("kind") ?: MihuuShortcutWidgetConfig.KIND_DAILY
                        val pinned = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val manager = android.appwidget.AppWidgetManager.getInstance(this)
                            if (manager.isRequestPinAppWidgetSupported) {
                                val providerClass = when (kind) {
                                    MihuuShortcutWidgetConfig.KIND_SHOPPING -> MihuuShoppingWidgetProvider::class.java
                                    MihuuShortcutWidgetConfig.KIND_GUARD -> MihuuWalletGuardWidgetProvider::class.java
                                    MihuuShortcutWidgetConfig.KIND_CORNER -> MihuuCornerWidgetProvider::class.java
                                    else -> MihuuDailyActionsWidgetProvider::class.java
                                }
                                manager.requestPinAppWidget(ComponentName(this, providerClass), null, null)
                            } else {
                                false
                            }
                        } else {
                            false
                        }
                        result.success(pinned)
                    }
                    "consumeLaunchAction" -> {
                        val action = pendingWidgetAction
                        pendingWidgetAction = null
                        result.success(action)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, soundChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playCoin" -> {
                        playChime(doubleArrayOf(987.77, 1318.51), 110)
                        result.success(null)
                    }
                    "playMeow" -> {
                        playMeowGlide()
                        result.success(null)
                    }
                    "playCelebration" -> {
                        playChime(doubleArrayOf(523.25, 659.25, 783.99, 1046.50), 95)
                        result.success(null)
                    }
                    "playSoftTick" -> {
                        playToneGlide(startFreq = 1200.0, endFreq = 900.0, durationMs = 28, volume = 0.14)
                        result.success(null)
                    }
                    "playPop" -> {
                        playToneGlide(startFreq = 280.0, endFreq = 560.0, durationMs = 55, volume = 0.24)
                        result.success(null)
                    }
                    "playChime" -> {
                        playChime(doubleArrayOf(783.99, 1046.50), 75)
                        result.success(null)
                    }
                    "playWoodTap" -> {
                        playToneGlide(startFreq = 420.0, endFreq = 210.0, durationMs = 45, volume = 0.26)
                        result.success(null)
                    }
                    "playWhoosh" -> {
                        playToneGlide(startFreq = 220.0, endFreq = 480.0, durationMs = 85, volume = 0.12)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, appIconChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "setIcon") {
                    val key = call.argument<String>("iconKey") ?: "minimal"
                    result.success(switchAppIcon(key))
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shareChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "shareText" -> {
                        val text = call.argument<String>("text") ?: ""
                        val title = call.argument<String>("title") ?: "Bagikan Rekap Mihuu"
                        val intent = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, text)
                        }
                        startActivity(Intent.createChooser(intent, title))
                        result.success(true)
                    }
                    "consumeSharedImage" -> {
                        val path = pendingSharedImagePath
                        pendingSharedImagePath = null
                        result.success(path)
                    }
                    "isPowerSaveMode" -> {
                        val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager
                        result.success(pm?.isPowerSaveMode ?: false)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, shakeChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                private var lastShakeMs = 0L

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    shakeListener?.let { sensorManager?.unregisterListener(it) }
                    shakeListener = null
                    val manager = getSystemService(Context.SENSOR_SERVICE) as? SensorManager ?: return
                    val accel = manager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) ?: return
                    sensorManager = manager
                    val listener = object : SensorEventListener {
                        override fun onSensorChanged(event: SensorEvent) {
                            val gx = event.values[0] / SensorManager.GRAVITY_EARTH
                            val gy = event.values[1] / SensorManager.GRAVITY_EARTH
                            val gz = event.values[2] / SensorManager.GRAVITY_EARTH
                            val gForce = sqrt((gx * gx + gy * gy + gz * gz).toDouble())
                            if (gForce > 2.35) {
                                val now = System.currentTimeMillis()
                                if (now - lastShakeMs > 1100L) {
                                    lastShakeMs = now
                                    events?.success(now)
                                }
                            }
                        }

                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                    }
                    shakeListener = listener
                    manager.registerListener(listener, accel, SensorManager.SENSOR_DELAY_UI)
                }

                override fun onCancel(arguments: Any?) {
                    shakeListener?.let { sensorManager?.unregisterListener(it) }
                    shakeListener = null
                }
            })

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, tiltChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    tiltListener?.let { sensorManager?.unregisterListener(it) }
                    tiltListener = null
                    val manager = getSystemService(Context.SENSOR_SERVICE) as? SensorManager ?: return
                    val sensor = manager.getDefaultSensor(Sensor.TYPE_GRAVITY)
                        ?: manager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
                        ?: return
                    sensorManager = manager
                    val listener = object : SensorEventListener {
                        private var lastEmitMs = 0L

                        override fun onSensorChanged(event: SensorEvent) {
                            val now = System.currentTimeMillis()
                            if (now - lastEmitMs < 40L) return
                            lastEmitMs = now
                            val nx = (event.values[0] / SensorManager.GRAVITY_EARTH).coerceIn(-1f, 1f)
                            val ny = (event.values[1] / SensorManager.GRAVITY_EARTH).coerceIn(-1f, 1f)
                            events?.success(listOf(nx.toDouble(), ny.toDouble()))
                        }

                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                    }
                    tiltListener = listener
                    manager.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_UI)
                }

                override fun onCancel(arguments: Any?) {
                    tiltListener?.let { sensorManager?.unregisterListener(it) }
                    tiltListener = null
                }
            })
    }

    private fun switchAppIcon(targetKey: String): Boolean {
        val targetAlias = iconAliases[targetKey] ?: return false
        return try {
            val pm = packageManager
            for ((key, alias) in iconAliases) {
                val state = if (key == targetKey) {
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                } else {
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED
                }
                pm.setComponentEnabledSetting(
                    ComponentName(packageName, alias),
                    state,
                    PackageManager.DONT_KILL_APP
                )
            }
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun playChime(freqs: DoubleArray, noteMs: Int) {
        thread(isDaemon = true) {
            val sampleRate = 22050
            val noteSamples = sampleRate * noteMs / 1000
            val totalSamples = noteSamples * freqs.size
            val buffer = ShortArray(totalSamples)
            for (n in freqs.indices) {
                val freq = freqs[n]
                val offset = n * noteSamples
                for (i in 0 until noteSamples) {
                    val env = 1.0 - (i.toDouble() / noteSamples)
                    val sample = sin(2.0 * PI * freq * i / sampleRate) * env * 0.25
                    buffer[offset + i] = (sample * Short.MAX_VALUE).toInt().toShort()
                }
            }
            writePcm(sampleRate, buffer)
        }
    }

    private fun playMeowGlide() {
        thread(isDaemon = true) {
            val sampleRate = 22050
            val totalSamples = sampleRate * 240 / 1000
            val buffer = ShortArray(totalSamples)
            var phase = 0.0
            for (i in 0 until totalSamples) {
                val t = i.toDouble() / totalSamples
                val freq = if (t < 0.45) 520.0 + (t / 0.45) * 320.0 else 840.0 - ((t - 0.45) / 0.55) * 280.0
                val env = sin(PI * t)
                phase += 2.0 * PI * freq / sampleRate
                buffer[i] = (sin(phase) * env * 0.22 * Short.MAX_VALUE).toInt().toShort()
            }
            writePcm(sampleRate, buffer)
        }
    }

    private fun playToneGlide(
        startFreq: Double,
        endFreq: Double,
        durationMs: Int,
        volume: Double,
    ) {
        thread(isDaemon = true) {
            val sampleRate = 22050
            val totalSamples = sampleRate * durationMs / 1000
            val buffer = ShortArray(totalSamples)
            var phase = 0.0
            for (i in 0 until totalSamples) {
                val t = i.toDouble() / totalSamples
                val freq = startFreq + (endFreq - startFreq) * t
                val env = (1.0 - t) * sin(PI * t)
                phase += 2.0 * PI * freq / sampleRate
                buffer[i] = (sin(phase) * env * volume * Short.MAX_VALUE).toInt().toShort()
            }
            writePcm(sampleRate, buffer)
        }
    }

    private fun writePcm(sampleRate: Int, buffer: ShortArray) {
        try {
            val minBuf = AudioTrack.getMinBufferSize(
                sampleRate,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            )
            val track = AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(sampleRate)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                        .build()
                )
                .setBufferSizeInBytes(maxOf(minBuf, buffer.size * 2))
                .setTransferMode(AudioTrack.MODE_STATIC)
                .build()
            track.write(buffer, 0, buffer.size)
            track.play()
            Thread.sleep((buffer.size * 1000L / sampleRate) + 40L)
            track.release()
        } catch (_: Exception) {
            // Safe no-op on audio errors.
        }
    }

    private fun unregisterSensors() {
        shakeListener?.let { sensorManager?.unregisterListener(it) }
        shakeListener = null
        tiltListener?.let { sensorManager?.unregisterListener(it) }
        tiltListener = null
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        unregisterSensors()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onDestroy() {
        unregisterSensors()
        super.onDestroy()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        extractLaunchAction(intent)?.let { pendingWidgetAction = it }
        extractSharedImagePath(intent)?.let { pendingSharedImagePath = it }
    }
}
