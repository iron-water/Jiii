package com.mindful.android.supervision

import android.Manifest
import android.app.Activity
import android.app.AppOpsManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Flutter-facing supervision API. MainActivity owns channel registration and calls this facade. */
class SupervisionBridge(private val activity: Activity) {
    private val store = SupervisionStore(activity)

    fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getSnapshot" -> result.success(snapshot())
                "saveRules" -> {
                    val args = call.arguments as? Map<*, *> ?: error("arguments must be a map")
                    val rules = SupervisionRules.parseRules(args["rules"])
                    store.saveRules(rules)
                    result.success(snapshot())
                }
                "setEnabled" -> {
                    val args = call.arguments as? Map<*, *> ?: error("arguments must be a map")
                    val enabled = args["enabled"] as? Boolean ?: error("enabled must be a boolean")
                    if (enabled) {
                        if (!hasUsageAccess()) throw IllegalStateException("usage_access_required")
                        if (!notificationsAllowed()) throw IllegalStateException("notifications_required")
                        store.setEnabled(true)
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                activity.startForegroundService(Intent(activity, SupervisionService::class.java))
                            } else activity.startService(Intent(activity, SupervisionService::class.java))
                        } catch (e: Exception) {
                            store.setEnabled(false)
                            throw e
                        }
                    } else {
                        store.setEnabled(false)
                        SupervisionService.reportError(null)
                        SupervisionService.cancelReminderNotifications(activity)
                        activity.stopService(Intent(activity, SupervisionService::class.java))
                        SupervisionService.clearObservation()
                    }
                    result.success(snapshot())
                }
                "openUsageAccess" -> {
                    activity.startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                    result.success(null)
                }
                "requestNotifications" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU && !notificationsAllowed()) {
                        ActivityCompat.requestPermissions(activity, arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIFICATION_REQUEST)
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: IllegalArgumentException) {
            result.error("invalid_argument", e.message, null)
        } catch (e: IllegalStateException) {
            result.error("permission_or_state", e.message, null)
        } catch (e: Exception) {
            result.error("supervision_error", e.message, null)
        }
    }

    fun dispose() = Unit

    private fun snapshot(): Map<String, Any?> = mapOf(
        "schemaVersion" to 1,
        "enabled" to store.enabled(),
        "rules" to store.rules().map { r -> mapOf("id" to r.id, "title" to r.title, "kind" to r.kind,
            "packageName" to r.packageName, "startsAtMs" to r.startsAtMs, "endsAtMs" to r.endsAtMs,
            "enabled" to r.enabled, "cooldownMinutes" to r.cooldownMinutes) },
        "events" to store.events().map { e -> mapOf("id" to e.id, "ruleId" to e.ruleId, "atMs" to e.atMs,
            "title" to e.title, "message" to e.message, "packageName" to e.packageName) },
        "usageAccess" to hasUsageAccess(),
        "notificationsAllowed" to notificationsAllowed(),
        "serviceRunning" to SupervisionService.isRunning(),
        "lastObservedPackage" to SupervisionService.lastObservedPackage(),
        "lastObservedAtMs" to SupervisionService.lastObservedAtMs(),
        "error" to (SupervisionService.currentError() ?: permissionError()),
    )

    private fun hasUsageAccess(): Boolean {
        val ops = activity.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ops.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, android.os.Process.myUid(), activity.packageName)
        } else @Suppress("DEPRECATION") ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS,
            android.os.Process.myUid(), activity.packageName)
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun notificationsAllowed(): Boolean = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
        activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED &&
            NotificationManagerCompat.from(activity).areNotificationsEnabled()
    } else {
        (activity.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).areNotificationsEnabled()
    }

    private fun permissionError(): String? = when {
        store.enabled() && !hasUsageAccess() -> "usage_access_revoked"
        store.enabled() && !notificationsAllowed() -> "notifications_revoked"
        else -> null
    }

    companion object { private const val NOTIFICATION_REQUEST = 4801 }
}
