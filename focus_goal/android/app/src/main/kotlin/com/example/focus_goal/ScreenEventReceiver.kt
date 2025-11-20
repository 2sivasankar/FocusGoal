package com.example.focus_goal

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.core.content.ContextCompat

class ScreenEventReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        Log.d("ScreenEventReceiver", "Received action: $action")

        val serviceIntent = Intent(context, ScreenTimeService::class.java)
        when (action) {
            Intent.ACTION_SCREEN_ON -> {
                serviceIntent.putExtra("event", "SCREEN_ON")
                // Use startForegroundService on newer Android
                ContextCompat.startForegroundService(context, serviceIntent)
            }
            Intent.ACTION_SCREEN_OFF -> {
                serviceIntent.putExtra("event", "SCREEN_OFF")
                ContextCompat.startForegroundService(context, serviceIntent)
            }
            Intent.ACTION_USER_PRESENT -> {
                serviceIntent.putExtra("event", "UNLOCK")
                ContextCompat.startForegroundService(context, serviceIntent)
            }
        }
    }
}
