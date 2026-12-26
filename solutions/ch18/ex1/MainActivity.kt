package com.rajkumarpanda.fcr.fcr_code

import android.os.BatteryManager
import android.os.StatFs
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

// Appendix E, Exercise 18.1: Chapter 18's MainActivity with the channel
// renamed to fcr.shop/device and a getBatteryLevel method.
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // #docregion battery
        MethodChannel(messenger, "fcr.shop/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getFreeDiskSpace" ->
                        result.success(StatFs(filesDir.path).availableBytes)
                    "getBatteryLevel" -> result.success(batteryLevel())
                    else -> result.notImplemented()
                }
            }
        // #enddocregion battery

        EventChannel(messenger, "fcr.shop/power_save")
            .setStreamHandler(PowerSaveStreamHandler(applicationContext))

        DeviceApi.setUp(messenger, AndroidDeviceApi(this))
    }

    // #docregion battery
    /** The charge in percent, or null when the device cannot tell. */
    private fun batteryLevel(): Int? {
        val battery = getSystemService(BATTERY_SERVICE) as BatteryManager
        val level =
            battery.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        // Integer.MIN_VALUE means "not supported" on this device.
        return if (level == Int.MIN_VALUE) null else level
    }
    // #enddocregion battery
}
