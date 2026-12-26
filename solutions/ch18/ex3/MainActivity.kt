package com.rajkumarpanda.fcr.fcr_code

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

// Appendix E, Exercise 18.3: the hand-written method channel is gone.
// #docregion activity
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        EventChannel(messenger, "fcr.shop/power_save")
            .setStreamHandler(PowerSaveStreamHandler(applicationContext))

        DeviceApi.setUp(messenger, AndroidDeviceApi(this))
    }
}
// #enddocregion activity
