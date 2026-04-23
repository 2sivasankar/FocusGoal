package com.example.focus_goal

import android.app.usage.UsageStats
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.*

class MainActivity: FlutterActivity() {
    private val CHANNEL = "focus_goal/screen_time"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getDailyScreenTime" -> {
                    val millis = getDailyScreenTimeMillis()
                    if (millis >= 0L) result.success(millis)
                    else result.error("NO_PERMISSION", "Usage access not granted or no data", null)
                }
                "openUsageSettings" -> {
                    openUsageAccessSettings()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun openUsageAccessSettings() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    private fun getDailyScreenTimeMillis(): Long {
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager

        // compute start of today local time
        val cal = Calendar.getInstance()
        cal.timeInMillis = System.currentTimeMillis()
        cal.set(Calendar.HOUR_OF_DAY, 0)
        cal.set(Calendar.MINUTE, 0)
        cal.set(Calendar.SECOND, 0)
        cal.set(Calendar.MILLISECOND, 0)
        val start = cal.timeInMillis
        val end = System.currentTimeMillis()

        try {
            // Aggregate usage stats map: packageName -> UsageStats
            val agg = usageStatsManager.queryAndAggregateUsageStats(start, end)
            if (agg == null || agg.isEmpty()) {
                // No data -> likely permission not granted
                return -1L
            }
            var totalForeground = 0L
            for ((_, usage) in agg) {
                // UsageStats.getTotalTimeInForeground() could be present or not across OEMs/versions
                // Try direct call first (if available), else fallback to reflection where necessary.
                val packageForeground: Long = try {
                    // Preferred API: UsageStats#getTotalTimeInForeground (may exist)
                    val method = usage.javaClass.getMethod("getTotalTimeInForeground")
                    (method.invoke(usage) as? Long) ?: 0L
                } catch (e: Exception) {
                    // Fallback: try field mTotalTimeForeground (some OEMs)
                    try {
                        val field = usage.javaClass.getDeclaredField("mTotalTimeForeground")
                        field.isAccessible = true
                        (field.get(usage) as? Long) ?: 0L
                    } catch (ex: Exception) {
                        // Last fallback: if SDK has "getTotalTimeVisible" or "getTotalTimeForeground" not present,
                        // we treat as 0 for that package.
                        0L
                    }
                }
                totalForeground += packageForeground
            }
            return totalForeground
        } catch (e: Exception) {
            e.printStackTrace()
            return -1L
        }
    }
}
