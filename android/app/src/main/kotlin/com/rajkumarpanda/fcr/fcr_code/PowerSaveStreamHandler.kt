package com.rajkumarpanda.fcr.fcr_code

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.PowerManager
import io.flutter.plugin.common.EventChannel

// #docregion handler
/** Sends `true`/`false` to Dart whenever Battery Saver changes. */
class PowerSaveStreamHandler(
    private val context: Context,
) : EventChannel.StreamHandler {
    private var receiver: BroadcastReceiver? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val power = context.getSystemService(PowerManager::class.java)
        events.success(power.isPowerSaveMode) // the current value first
        receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                events.success(power.isPowerSaveMode)
            }
        }
        // A protected system broadcast: no export flag is needed.
        context.registerReceiver(
            receiver,
            IntentFilter(PowerManager.ACTION_POWER_SAVE_MODE_CHANGED),
        )
    }

    override fun onCancel(arguments: Any?) {
        receiver?.let(context::unregisterReceiver)
        receiver = null
    }
}
// #enddocregion handler
