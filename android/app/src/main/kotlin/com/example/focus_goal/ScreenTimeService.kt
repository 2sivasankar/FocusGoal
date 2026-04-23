// /home/sivasankar/e4/sem1/MajorProject/FocusGoal/focus_goal/android/app/src/main/res
package com.example.focus_goal

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import android.os.IBinder
import android.os.SystemClock
import android.util.Log
import com.google.firebase.database.FirebaseDatabase
import java.text.SimpleDateFormat
import java.util.*

class ScreenTimeService : Service() {

    companion object {
        private const val PREFS = "screen_prefs_v1"
        private const val KEY_TOTAL_MS_PREFIX = "total_ms_" // + yyyy-MM-dd
        private const val KEY_UNLOCKS_PREFIX = "unlocks_" // + yyyy-MM-dd
        private const val CHANNEL_ID = "focus_goal_screen_time"
    }

    private var lastScreenOnTime = 0L
    private var db = FirebaseDatabase.getInstance().reference
    private lateinit var prefs: SharedPreferences

    override fun onCreate() {
        super.onCreate()
        prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        createNotificationChannel()
        startForegroundIfNeeded()
    }

   override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
    Log.d("FG_SERVICE", "onStartCommand CALLED")

    val event = intent?.getStringExtra("event")
    Log.d("FG_SERVICE", "Received event = $event")

    when (event) {
        "SCREEN_ON" -> {
            Log.d("FG_SERVICE", "SCREEN_ON → Starting timer")
            lastScreenOnTime = SystemClock.elapsedRealtime()
        }

        "SCREEN_OFF" -> {
            Log.d("FG_SERVICE", "SCREEN_OFF → Calculating session")

            if (lastScreenOnTime > 0) {
                val sessionMs = SystemClock.elapsedRealtime() - lastScreenOnTime
                Log.d("FG_SERVICE", "Session length = $sessionMs ms")
                addSessionToToday(sessionMs)
            }

            uploadTodayToFirebase()
            lastScreenOnTime = 0L
        }

        "UNLOCK" -> {
            Log.d("FG_SERVICE", "UNLOCK → Incrementing unlock count")
            incrementUnlocks()
        }

        else -> {
            Log.d("FG_SERVICE", "No event → starting foreground notification")
            startForegroundIfNeeded()
        }
    }

    return START_STICKY
}


    private fun addSessionToToday(sessionMs: Long) {
        val today = currentDateString()
        val key = KEY_TOTAL_MS_PREFIX + today
        val current = prefs.getLong(key, 0L)
        prefs.edit().putLong(key, current + sessionMs).apply()
        Log.d("FG_SERVICE", "addSessionToToday: Adding $sessionMs ms for $today")

        Log.d("ScreenTimeService", "Added $sessionMs ms to $today (total now ${current + sessionMs})")
    }

    private fun incrementUnlocks() {
        val today = currentDateString()
        val key = KEY_UNLOCKS_PREFIX + today
        val current = prefs.getInt(key, 0)
        prefs.edit().putInt(key, current + 1).apply()
        Log.d("FG_SERVICE", "incrementUnlocks: Today unlocks = ${current + 1}")

        Log.d("ScreenTimeService", "Unlock incremented for $today -> ${current + 1}")
    }

    private fun uploadTodayToFirebase() {
        val today = currentDateString()
        val totalMs = prefs.getLong(KEY_TOTAL_MS_PREFIX + today, 0L)
        val unlocks = prefs.getInt(KEY_UNLOCKS_PREFIX + today, 0)

        val payload = mapOf(
            "date" to today,
            "totalScreenTime" to (totalMs / 1000), // seconds
            "unlocks" to unlocks,
            "device" to "mobile"
        )
        Log.d("FG_SERVICE", "Uploading to Firebase: $payload")


        db.child("mobile_screentime").child(today).setValue(payload)
            .addOnSuccessListener {
                Log.d("ScreenTimeService", "Uploaded mobile screentime: $payload")
            }
            .addOnFailureListener { e ->
                Log.w("ScreenTimeService", "Upload failed", e)
            }
    }

    private fun currentDateString(): String {
        val sdf = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault())
        return sdf.format(Date())
    }

    override fun onBind(intent: Intent?): IBinder? = null

    // Notification to keep service alive briefly; small and low priority
    private fun startForegroundIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notification = createNotification()
            startForeground(12345, notification)
        }
    }

    private fun createNotification(): Notification {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "FocusGoal ScreenTime",
                NotificationManager.IMPORTANCE_LOW
            )
            nm.createNotificationChannel(channel)
        }
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            android.app.Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            android.app.Notification.Builder(this)
        }
        builder.setContentTitle("FocusGoal")
            .setContentText("Tracking screen time")
            .setSmallIcon(android.R.drawable.ic_menu_recent_history)
            .setOngoing(false)
        return builder.build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (nm.getNotificationChannel(CHANNEL_ID) == null) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    "FocusGoal ScreenTime",
                    NotificationManager.IMPORTANCE_LOW
                )
                nm.createNotificationChannel(channel)
            }
        }
    }
}
