package com.mindful.android.supervision

import android.Manifest
import android.app.AppOpsManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.app.KeyguardManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import androidx.core.app.NotificationCompat

/** Local, foreground-only polling. It never blocks or launches another application. */
class SupervisionService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private lateinit var store: SupervisionStore
    private var activePackage: String? = null
    private var activeAt: Long? = null
    private var lastQuery = 0L
    private var receiverRegistered = false
    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == Intent.ACTION_SCREEN_OFF) clearLocalObservation()
        }
    }
    private val poll = object : Runnable {
        override fun run() {
            if (!store.enabled()) { stopSelf(); return }
            if (!hasUsageAccess() || !notificationsAllowed()) {
                errorText = if (!hasUsageAccess()) "usage_access_revoked" else "notifications_revoked"
                store.setEnabled(false)
                stopSelf()
                return
            }
            errorText = null
            try {
                observeForeground()
                evaluate(System.currentTimeMillis())
            } catch (_: SecurityException) {
                errorText = "usage_access_revoked"
                store.setEnabled(false)
                stopSelf()
                return
            } catch (_: Exception) {
                errorText = "supervision_runtime_error"
                store.setEnabled(false)
                stopSelf()
                return
            }
            handler.postDelayed(this, INTERVAL_MS)
        }
    }

    override fun onCreate() {
        super.onCreate()
        store = SupervisionStore(this)
        running = true
        ensureChannels()
        if (!notificationsAllowed()) { errorText = "notifications_revoked"; store.setEnabled(false); stopSelf(); return }
        startForeground(ONGOING_ID, buildOngoing())
        val filter = IntentFilter(Intent.ACTION_SCREEN_OFF)
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(screenReceiver, filter, RECEIVER_NOT_EXPORTED)
        else @Suppress("DEPRECATION") registerReceiver(screenReceiver, filter)
        receiverRegistered = true
        handler.post(poll)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        if (receiverRegistered) runCatching { unregisterReceiver(screenReceiver) }
        clearLocalObservation()
        running = false
        cancelReminderNotifications(this)
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun observeForeground() {
        val now = System.currentTimeMillis()
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        val keyguard = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        if (!power.isInteractive || keyguard.isKeyguardLocked) {
            clearLocalObservation()
            return
        }
        if (lastQuery == 0L) lastQuery = now - 60_000L
        val manager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val events = manager.queryEvents(lastQuery, now)
        val event = UsageEvents.Event()
        var found = false
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            when (event.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED,
                UsageEvents.Event.MOVE_TO_FOREGROUND -> {
                    if (!event.packageName.isNullOrBlank()) {
                        activePackage = event.packageName
                        activeAt = event.timeStamp
                        found = true
                    }
                }
                UsageEvents.Event.ACTIVITY_PAUSED,
                UsageEvents.Event.MOVE_TO_BACKGROUND -> if (activePackage == event.packageName) {
                    activePackage = null
                    activeAt = null
                    found = true
                }
            }
        }
        lastQuery = now
        // The current foreground app remains current between usage events. The initial state stays unknown
        // unless a recent resume event was observed in this process.
        if (!found && activePackage == null) return
        observedPackage = activePackage
        observedAt = activeAt
    }

    private fun evaluate(now: Long) {
        val packageName = activePackage
        val rules = store.rules()
        for (rule in rules) {
            if (!SupervisionRules.isActive(rule, now)) continue
            val eligible = when (rule.kind) {
                "task" -> !store.taskWasSent(rule)
                "avoidApp" -> SupervisionRules.shouldAlertAvoidApp(
                    rule, now, packageName, store.lastAlert(rule)
                )
                else -> false
            }
            if (!eligible) continue
            val event = SupervisionStore.newEvent(rule, now, packageName)
            if (postReminder(rule.id, event)) store.recordAlert(rule, event)
        }
    }

    private fun postReminder(id: String, event: SupervisionRules.Event): Boolean {
        if (!notificationsAllowed() || !store.enabled()) return false
        val notification = NotificationCompat.Builder(this, REMINDER_CHANNEL)
            .setSmallIcon(com.mindful.android.R.drawable.ic_mindful_notification)
            .setContentTitle(event.title).setContentText(event.message)
            .setStyle(NotificationCompat.BigTextStyle().bigText(event.message))
            .setAutoCancel(true).setPriority(NotificationCompat.PRIORITY_HIGH).build()
        return runCatching {
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).notify(
                "jiii_supervision_$id", id.hashCode(), notification
            )
            true
        }.getOrDefault(false)
    }

    private fun buildOngoing(): Notification = NotificationCompat.Builder(this, SERVICE_CHANNEL)
        .setSmallIcon(com.mindful.android.R.drawable.ic_mindful_notification)
        .setContentTitle("监督提醒已运行").setContentText("正在本机检查已启用的规则")
        .setOngoing(true).setCategory(NotificationCompat.CATEGORY_SERVICE).build()

    private fun ensureChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(NotificationChannel(SERVICE_CHANNEL, "监督服务", NotificationManager.IMPORTANCE_LOW))
            manager.createNotificationChannel(NotificationChannel(REMINDER_CHANNEL, "监督提醒", NotificationManager.IMPORTANCE_HIGH))
        }
    }

    private fun hasUsageAccess(): Boolean {
        val ops = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        @Suppress("DEPRECATION")
        return ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, android.os.Process.myUid(), packageName) == AppOpsManager.MODE_ALLOWED
    }

    private fun notificationsAllowed(): Boolean = if (Build.VERSION.SDK_INT >= 33) {
        checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED &&
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).areNotificationsEnabled()
    } else (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).areNotificationsEnabled()

    private fun clearLocalObservation() {
        activePackage = null; activeAt = null; observedPackage = null; observedAt = null
        lastQuery = System.currentTimeMillis()
    }

    companion object {
        private const val INTERVAL_MS = 5_000L
        private const val ONGOING_ID = 78140
        private const val SERVICE_CHANNEL = "jiii_supervision_service"
        private const val REMINDER_CHANNEL = "jiii_supervision_reminder"
        @Volatile private var running = false
        @Volatile private var observedPackage: String? = null
        @Volatile private var observedAt: Long? = null
        @Volatile private var errorText: String? = null

        fun isRunning() = running
        fun lastObservedPackage() = observedPackage
        fun lastObservedAtMs() = observedAt
        fun currentError() = errorText
        fun reportError(value: String?) { errorText = value }
        fun clearObservation() { observedPackage = null; observedAt = null }
        fun cancelReminderNotifications(context: Context) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.activeNotifications.filter { it.tag?.startsWith("jiii_supervision_") == true }
                .forEach { manager.cancel(it.tag, it.id) }
        }
    }
}
