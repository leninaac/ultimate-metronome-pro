package br.com.lenin.canuto.ultimate_metronome_pro

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import br.com.lenin.canuto.ultimate_metronome_pro.R
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    // ─── Canais ──────────────────────────────────────────────────────────────

    // Canal de alarme/notificação (existente)
    private val ALARM_CHANNEL = "br.com.lenin.canuto.ultimateMetronomePro"

    // Canais do metrônomo nativo (novos)
    private val METRONOME_METHOD_CHANNEL = "br.com.lenincanuto.ultimateMetronomePro/metronome"
    private val METRONOME_EVENT_CHANNEL  = "br.com.lenincanuto.ultimateMetronomePro/metronome/beats"

    // ─── Notificações ────────────────────────────────────────────────────────

    private val NOTIFICATION_CHANNEL_ID   = "metronome_notification_channel"
    private val NOTIFICATION_CHANNEL_NAME = "Alertas do Metrônomo"
    private val NOTIFICATION_ID           = 1

    companion object {
        private const val REQUEST_PERMISSION_CODE = 1001
    }

    // ─── Engine nativa ───────────────────────────────────────────────────────

    private lateinit var metronomeEngine: MetronomeEngine

    // ─── Lifecycle ───────────────────────────────────────────────────────────

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        metronomeEngine = MetronomeEngine(this)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED
            ) {
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    REQUEST_PERMISSION_CODE
                )
            }
        }
    }

    override fun onDestroy() {
        metronomeEngine.dispose()
        stopMetronomeService()   // garante que a notificação de foreground seja removida
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    // ─── Channels ────────────────────────────────────────────────────────────

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        registerAlarmChannel(flutterEngine)
        registerMetronomeChannels(flutterEngine)
    }

    // Canal de notificações/alarme (inalterado)
    private fun registerAlarmChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALARM_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "showNotification") {
                    val title = call.argument<String>("title")
                    val body  = call.argument<String>("body")
                    if (title != null && body != null) {
                        showNotification(title, body)
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENTS", "Título ou corpo não podem ser nulos", null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    // MethodChannel + EventChannel do metrônomo nativo
    private fun registerMetronomeChannels(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // EventChannel — emite batidas para o Flutter
        EventChannel(messenger, METRONOME_EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                    metronomeEngine.eventSink = sink
                }
                override fun onCancel(arguments: Any?) {
                    metronomeEngine.eventSink = null
                }
            })

        // MethodChannel — recebe comandos do Flutter
        MethodChannel(messenger, METRONOME_METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "initialize" -> {
                        val tick1 = call.argument<ByteArray>("tick1") ?: return@setMethodCallHandler result.error("ARGS", "tick1 ausente", null)
                        val tick2 = call.argument<ByteArray>("tick2") ?: return@setMethodCallHandler result.error("ARGS", "tick2 ausente", null)
                        metronomeEngine.initialize(tick1, tick2)
                        result.success(null)
                    }
                    "start" -> {
                        val intervalMs = (call.argument<Int>("intervalMs") ?: 500).toLong()
                        val numerator  = call.argument<Int>("numerator") ?: 4
                        val muteList   = call.argument<List<Boolean>>("mutePattern") ?: listOf(true)
                        val muteArray  = muteList.toBooleanArray()
                        metronomeEngine.start(intervalMs, numerator, muteArray)
                        startMetronomeService()  // vai para foreground: OS não mata o processo
                        result.success(null)
                    }
                    "stop"   -> {
                        metronomeEngine.stop()
                        stopMetronomeService()   // remove notificação + para o serviço
                        result.success(null)
                    }
                    "pause"  -> { metronomeEngine.pause();  result.success(null) }
                    "resume" -> { metronomeEngine.resume(); result.success(null) }
                    "updateBpm" -> {
                        val intervalMs = (call.argument<Int>("intervalMs") ?: 500).toLong()
                        metronomeEngine.updateBpm(intervalMs)
                        result.success(null)
                    }
                    "updateSounds" -> {
                        val tick1 = call.argument<ByteArray>("tick1") ?: return@setMethodCallHandler result.error("ARGS", "tick1 ausente", null)
                        val tick2 = call.argument<ByteArray>("tick2") ?: return@setMethodCallHandler result.error("ARGS", "tick2 ausente", null)
                        metronomeEngine.updateSounds(tick1, tick2)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // ─── Background audio: ForegroundService ────────────────────────────────

    /**
     * Inicia o MetronomeService como foreground.
     * Enquanto o serviço estiver no foreground o OS não mata o processo,
     * mantendo o MetronomeEngine (e seu HandlerThread) vivo em background.
     */
    private fun startMetronomeService() {
        val intent = Intent(this, MetronomeService::class.java).apply {
            action = MetronomeService.ACTION_START
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    /** Para o MetronomeService, removendo a notificação persistente. */
    private fun stopMetronomeService() {
        val intent = Intent(this, MetronomeService::class.java).apply {
            action = MetronomeService.ACTION_STOP
        }
        startService(intent)
    }

    // ─── Notificações ────────────────────────────────────────────────────────

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                NOTIFICATION_CHANNEL_ID,
                NOTIFICATION_CHANNEL_NAME,
                NotificationManager.IMPORTANCE_HIGH
            ).apply { description = "Notificações para alertas do metrônomo" }

            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                .createNotificationChannel(channel)
        }
    }

    private fun showNotification(title: String, body: String) {
        createNotificationChannel()
        val notification = NotificationCompat.Builder(this, NOTIFICATION_CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .build()
        NotificationManagerCompat.from(this).notify(NOTIFICATION_ID, notification)
    }
}