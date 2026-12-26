import Flutter
import UIKit

// Appendix E, Exercise 18.1: the iOS side of the renamed channel. In
// AppDelegate.swift, replace the "fcr.shop/storage" channel with:
//
//   FlutterMethodChannel(name: "fcr.shop/device", binaryMessenger: messenger)
//     .setMethodCallHandler(handleDeviceCall)
//
// Not compiled by the book's build, which runs on Windows.

// #docregion battery-swift
func handleDeviceCall(_ call: FlutterMethodCall, result: FlutterResult) {
  switch call.method {
  case "getFreeDiskSpace":
    let home = URL(fileURLWithPath: NSHomeDirectory())
    let values = try? home.resourceValues(
      forKeys: [.volumeAvailableCapacityForImportantUsageKey])
    if let bytes = values?.volumeAvailableCapacityForImportantUsage {
      result(bytes)
    } else {
      result(FlutterError(
        code: "UNAVAILABLE", message: "Free space unknown", details: nil))
    }
  case "getBatteryLevel":
    let device = UIDevice.current
    device.isBatteryMonitoringEnabled = true  // otherwise always -1
    let level = device.batteryLevel  // 0.0 to 1.0, or -1 when unknown
    result(level < 0 ? nil : Int((level * 100).rounded()))
  default:
    result(FlutterMethodNotImplemented)
  }
}
// #enddocregion battery-swift
