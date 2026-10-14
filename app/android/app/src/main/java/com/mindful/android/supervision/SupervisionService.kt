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
import android.os.SystemClock
import androidx.core.app.NotificationCompat

/** Local, foreground-only polling. It never blocks or launches another application. */
class SupervisionService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private lateinit var store: SupervisionStore
    private lateinit var observationSession: ObservationSession
    private var reducer = ForegroundReducer(0L)
    private var queryWindow = ForegroundQueryWindow(0L, 0L)
    private var stopReason: String? = null
    private var receiverRegistered = false
    private var foregroundStarted = false
    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == Intent.ACTION_SCREEN_OFF) {
                try {
                    // Re-read Power/keyguard: a delayed broadcast is not proof that the
                    // screen is still off at this observation's write time.
                    if (store.enabled()) observeForeground() else clearLocalObservation()
                } catch (_: SecurityException) {
                    stopReason = "permission_revoked"
                    failStartup("usage_access_revoked")
                } catch (_: SupervisionStore.StorageException) {
                    failStartup("storage_error")
                } catch (_: Exception) {
                    failStartup("supervision_runtime_error")
                }
            }
        }
    }
    private val poll = object : Runnable {
        override fun run() {
            try {
                if (!store.enabled()) { stopReason = "service_disabled"; stopSelf(); return }
                if (!hasUsageAccess() || !notificationsAllowed()) {
                    stopReason = "permission_revoked"
                    failStartup(if (!hasUsageAccess()) "usage_access_revoked" else "notifications_revoked")
                    return
                }
                errorText = null
                observeForeground()
                evaluate(System.currentTimeMillis())
            } catch (_: SecurityException) {
                stopReason = "permission_revoked"
                failStartup("usage_access_revoked")
                return
            } catch (_: SupervisionStore.StorageException) {
                failStartup("storage_error")
                return
            } catch (_: Exception) {
                failStartup("supervision_runtime_error")
                return
            }
            handler.postDelayed(this, INTERVAL_MS)
        }
    }

    override fun onCreate() {
        super.onCreate()
        store = SupervisionStore(this)
        observationSession = ObservationSession(store)
        running = false
        try {
            if (!store.enabled()) { stopReason = "service_disabled"; stopSelf(); return }
            observationSession.start(System.currentTimeMillis(), SystemClock.elapsedRealtime())
            ensureChannels()
            if (!hasUsageAccess() || !notificationsAllowed()) {
                stopReason = "permission_revoked"
                failStartup(if (!hasUsageAccess()) "usage_access_revoked" else "notifications_revoked")
                return
            }
            startForeground(ONGOING_ID, buildOngoing())
            foregroundStarted = true
            val filter = IntentFilter(Intent.ACTION_SCREEN_OFF)
            if (Build.VERSION.SDK_INT >= 33) registerReceiver(screenReceiver, filter, RECEIVER_NOT_EXPORTED)
            else @Suppress("DEPRECATION") registerReceiver(screenReceiver, filter)
            receiverRegistered = true
            val startedAt = System.currentTimeMillis()
            reducer = ForegroundReducer(startedAt)
            queryWindow = ForegroundQueryWindow(startedAt, SystemClock.elapsedRealtime())
            running = true
            errorText = null
            handler.post(poll)
        } catch (_: SupervisionStore.StorageException) {
            failStartup("storage_error")
        } catch (_: Exception) {
            failStartup("service_start_failed")
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        if (receiverRegistered) runCatching { unregisterReceiver(screenReceiver) }
        try {
            val reason = stopReason ?: if (store.enabled()) "service_destroyed" else "service_disabled"
            observationSession.stop(System.currentTimeMillis(), SystemClock.elapsedRealtime(), reason)
        } catch (_: SupervisionStore.StorageException) {
            errorText = "storage_error"
        }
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
            observationSession.sample(System.currentTimeMillis(), SystemClock.elapsedRealtime(),
                power.isInteractive, keyguard.isKeyguardLocked, true, reducer.current())
            return
        }
        val manager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val window = queryWindow.next(now, SystemClock.elapsedRealtime())
        if (window.reset) reducer = ForegroundReducer(now)
        val events = manager.queryEvents(window.fromMs, now)
        if (events == null) {
            publishObservation(reducer.reduce(null, now))
            observationSession.sample(System.currentTimeMillis(), SystemClock.elapsedRealtime(),
                power.isInteractive, keyguard.isKeyguardLocked, false, reducer.current())
            return
        }
        val translated = ArrayList<ForegroundReducer.Event>()
        val event = UsageEvents.Event()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val kind = when (event.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED, UsageEvents.Event.MOVE_TO_FOREGROUND -> ForegroundReducer.Kind.RESUMED
                UsageEvents.Event.ACTIVITY_PAUSED, UsageEvents.Event.MOVE_TO_BACKGROUND -> ForegroundReducer.Kind.PAUSED
                UsageEvents.Event.ACTIVITY_STOPPED -> ForegroundReducer.Kind.STOPPED
                UsageEvents.Event.SCREEN_NON_INTERACTIVE -> ForegroundReducer.Kind.SCREEN_NON_INTERACTIVE
                UsageEvents.Event.KEYGUARD_SHOWN -> ForegroundReducer.Kind.KEYGUARD_SHOWN
                else -> null
            }
            if (kind != null) translated.add(ForegroundReducer.Event(kind, event.packageName, event.timeStamp))
        }
        val state = reducer.reduce(translated, now)
        if (!power.isInteractive || keyguard.isKeyguardLocked) clearLocalObservation()
        else publishObservation(state)
        observationSession.sample(System.currentTimeMillis(), SystemClock.elapsedRealtime(),
            power.isInteractive, keyguard.isKeyguardLocked, true, reducer.current())
    }

    private fun evaluate(now: Long) {
        val packageName = reducer.current().packageName
        val rules = store.rules()
        for (rule in rules) {
            if (!SupervisionRules.isActive(rule, now) || store.shouldSuppress(rule, now)) continue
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
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val channelAllowed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            ReminderNotificationPolicy.channelEnabled(Build.VERSION.SDK_INT,
                manager.getNotificationChannel(REMINDER_CHANNEL)?.importance)
        } else true
        if (!channelAllowed) {
            errorText = "reminder_channel_disabled"
            return false
        }
        val notifyReturnedNormally = runCatching {
            manager.notify("jiii_supervision_$id", id.hashCode(), notification)
            true
        }.getOrDefault(false)
        val posted = ReminderNotificationPolicy.wasSuccessfullyPosted(channelAllowed, notifyReturnedNormally)
        if (!posted) errorText = "reminder_post_failed"
        return posted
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
        val now = System.currentTimeMillis()
        reducer = ForegroundReducer(now)
        observedPackage = null; observedAt = null
        queryWindow = ForegroundQueryWindow(now, SystemClock.elapsedRealtime())
    }

    private fun publishObservation(state: ForegroundReducer.State) {
        observedPackage = state.packageName
        observedAt = state.observedAtMs
    }

    private fun failStartup(error: String) {
        if (stopReason == null) stopReason = "service_destroyed"
        errorText = error
        running = false
        clearLocalObservation()
        runCatching { store.setEnabled(false) }.onFailure { errorText = "storage_error" }
        if (foregroundStarted) {
            runCatching { stopForeground(STOP_FOREGROUND_REMOVE) }
            foregroundStarted = false
        }
        if (receiverRegistered) {
            runCatching { unregisterReceiver(screenReceiver) }
            receiverRegistered = false
        }
        stopSelf()
    }

    companion object {
        private const val INTERVAL_MS = 5_000L
        private const val ONGOING_ID = 78140
        private const val SERVICE_CHANNEL = "jiii_supervision_service"
        const val REMINDER_CHANNEL_ID = "jiii_supervision_reminder"
        private const val REMINDER_CHANNEL = REMINDER_CHANNEL_ID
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
            runCatching {
                val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                manager.activeNotifications.filter { it.tag?.startsWith("jiii_supervision_") == true }
                    .forEach { manager.cancel(it.tag, it.id) }
            }
        }
    }
}
