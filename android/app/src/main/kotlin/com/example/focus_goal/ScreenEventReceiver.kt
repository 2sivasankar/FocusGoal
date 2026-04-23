// focus_goal/android/app/src/main/kotlin/com/example/focus_goal/ScreenEventReceiver.kt
package com.example.focus_goal

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.core.content.ContextCompat

class ScreenEventReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {

        // Debug log to verify the receiver fired
        Log.d("FG_RECEIVER", "onReceive called")

        val action = intent.action
        Log.d("FG_RECEIVER", "Received action: $action")

        val serviceIntent = Intent(context, ScreenTimeService::class.java)

        when (action) {
            Intent.ACTION_SCREEN_ON -> {
                Log.d("FG_RECEIVER", "Starting service EVENT = SCREEN_ON")
                serviceIntent.putExtra("event", "SCREEN_ON")
                ContextCompat.startForegroundService(context, serviceIntent)
            }
            Intent.ACTION_SCREEN_OFF -> {
                Log.d("FG_RECEIVER", "Starting service EVENT = SCREEN_OFF")
                serviceIntent.putExtra("event", "SCREEN_OFF")
                ContextCompat.startForegroundService(context, serviceIntent)
            }
            Intent.ACTION_USER_PRESENT -> {
                Log.d("FG_RECEIVER", "Starting service EVENT = UNLOCK")
                serviceIntent.putExtra("event", "UNLOCK")
                ContextCompat.startForegroundService(context, serviceIntent)
            }
            else -> {
                Log.d("FG_RECEIVER", "Unknown action received")
            }
        }
    }
}
