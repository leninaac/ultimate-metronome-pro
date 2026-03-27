package br.com.lenin.canuto.ultimate_metronome_pro

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import br.com.lenin.canuto.ultimate_metronome_pro.R

/**
 * ForegroundService que mantém o processo vivo enquanto o metrônomo está tocando.
 *
 * Responsabilidades:
 *  - Exibir a notificação persistente de "em execução" para o OS não matar o processo.
 *  - Remover a notificação e se encerrar quando o metrônomo para.
 *
 * O MetronomeEngine continua instanciado em MainActivity — o mesmo processo não é
 * interrompido enquanto este serviço estiver como foreground.
 */
class MetronomeService : Service() {

    companion object {
        const val FOREGROUND_NOTIFICATION_ID = 2
        const val FOREGROUND_CHANNEL_ID      = "metronome_running_channel"
        const val FOREGROUND_CHANNEL_NAME    = "Metrônomo em execução"
        const val ACTION_START               = "br.com.lenincanuto.metronome.START"
        const val ACTION_STOP                = "br.com.lenincanuto.metronome.STOP"
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START -> startMetronomeNotification()
            ACTION_STOP  -> {
                stopMetronomeNotification()
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }

    // ─── Foreground notification ──────────────────────────────────────────────

    private fun startMetronomeNotification() {
        createChannel()

        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            this, 0, launchIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

        val notification = NotificationCompat.Builder(this, FOREGROUND_CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("Ultimate Metronome Pro")
            .setContentText("Metrônomo em execução")
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setSilent(true)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                FOREGROUND_NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
            )
        } else {
            startForeground(FOREGROUND_NOTIFICATION_ID, notification)
        }
    }

    private fun stopMetronomeNotification() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                FOREGROUND_CHANNEL_ID,
                FOREGROUND_CHANNEL_NAME,
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "Indica que o metrônomo está tocando em segundo plano"
                setSound(null, null)
                enableVibration(false)
            }
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                .createNotificationChannel(channel)
        }
    }
}
