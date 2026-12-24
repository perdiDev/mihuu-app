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
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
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
    private var pendingWidgetAction: String? = null
    private var sensorManager: SensorManager? = null
    private var shakeListener: SensorEventListener? = null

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

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingWidgetAction = extractLaunchAction(intent)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateWidget" -> {
                        val balanceText = call.argument<String>("balanceText") ?: "Rp0"
                        val hidden = call.argument<Boolean>("hidden") ?: false
                        val prefs = getSharedPreferences(
                            MihuuHomeWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        val editor = prefs.edit().putBoolean(MihuuHomeWidgetProvider.KEY_HIDDEN, hidden)
                        if (!hidden) {
                            editor.putString(MihuuHomeWidgetProvider.KEY_BALANCE_TEXT, balanceText)
                        }
                        editor.apply()
                        MihuuHomeWidgetProvider.refreshAll(this)
                        result.success(null)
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
                if (call.method == "shareText") {
                    val text = call.argument<String>("text") ?: ""
                    val title = call.argument<String>("title") ?: "Bagikan Rekap Mihuu"
                    val intent = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_TEXT, text)
                    }
                    startActivity(Intent.createChooser(intent, title))
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, shakeChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                private var lastShakeMs = 0L

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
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

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        pendingWidgetAction = extractLaunchAction(intent)
    }
}
