import Flutter
import UIKit

// Appendix E, Exercise 18.3: Chapter 18's IosDeviceApi with the new
// method. Delete the FlutterMethodChannel block from AppDelegate.swift.
// Not compiled by the book's build, which runs on Windows.
class IosDeviceApi: DeviceApi {
  func getDeviceInfo() throws -> DeviceInfo {
    let device = UIDevice.current
    let version = Bundle.main.object(
      forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    return DeviceInfo(
      manufacturer: "Apple",
      model: device.model,
      osName: device.systemName,
      osVersion: device.systemVersion,
      appVersion: version ?? "?")
  }

  func openAppSettings() throws -> Bool {
    guard let url = URL(string: UIApplication.openSettingsURLString)
    else { return false }
    UIApplication.shared.open(url)
    return true
  }

  // #docregion free-space-swift
  func getFreeDiskSpace() throws -> Int64 {
    let home = URL(fileURLWithPath: NSHomeDirectory())
    let values = try home.resourceValues(
      forKeys: [.volumeAvailableCapacityForImportantUsageKey])
    guard let bytes = values.volumeAvailableCapacityForImportantUsage else {
      // A thrown PigeonError reaches Dart as a PlatformException.
      throw PigeonError(
        code: "UNAVAILABLE", message: "Free space unknown", details: nil)
    }
    return bytes
  }
  // #enddocregion free-space-swift
}
