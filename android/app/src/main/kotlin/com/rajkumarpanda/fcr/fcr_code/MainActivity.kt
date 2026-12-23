package com.rajkumarpanda.fcr.fcr_code

import android.os.StatFs
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

// #docregion activity
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // Registers the plugins from pubspec.yaml; keep this call.
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "fcr.shop/storage")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getFreeDiskSpace" ->
                        result.success(StatFs(filesDir.path).availableBytes)
                    else -> result.notImplemented()
                }
            }

        EventChannel(messenger, "fcr.shop/power_save")
            .setStreamHandler(PowerSaveStreamHandler(applicationContext))

        DeviceApi.setUp(messenger, AndroidDeviceApi(this))
    }
}
// #enddocregion activity
