package com.rajkumarpanda.fcr.fcr_code

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.StatFs
import android.provider.Settings

// Appendix E, Exercise 18.3: Chapter 18's AndroidDeviceApi, with
// getFreeDiskSpace from the regenerated Pigeon interface.
class AndroidDeviceApi(private val activity: Activity) : DeviceApi {
    override fun getDeviceInfo() = DeviceInfo(
        manufacturer = Build.MANUFACTURER,
        model = Build.MODEL,
        osName = "Android",
        osVersion = "${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})",
        appVersion = activity.packageManager
            .getPackageInfo(activity.packageName, 0).versionName ?: "?",
    )

    override fun openAppSettings(): Boolean {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", activity.packageName, null),
        )
        return try {
            activity.startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    // #docregion free-space-kotlin
    // A Long, as Pigeon generates for a Dart int: no casts, no method
    // name to misspell.
    override fun getFreeDiskSpace(): Long =
        StatFs(activity.filesDir.path).availableBytes
    // #enddocregion free-space-kotlin
}
