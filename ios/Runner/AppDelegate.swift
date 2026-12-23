import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // #docregion engine
  func didInitializeImplicitFlutterEngine(
    _ engineBridge: FlutterImplicitEngineBridge
  ) {
    // Registers the plugins from pubspec.yaml; keep this call.
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard
      let registrar = engineBridge.pluginRegistry
        .registrar(forPlugin: "ShopDevice")
    else { return }
    let messenger = registrar.messenger()

    FlutterMethodChannel(name: "fcr.shop/storage", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "getFreeDiskSpace" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let home = URL(fileURLWithPath: NSHomeDirectory())
        let values = try? home.resourceValues(
          forKeys: [.volumeAvailableCapacityForImportantUsageKey])
        if let bytes = values?.volumeAvailableCapacityForImportantUsage {
          result(bytes)
        } else {
          result(FlutterError(
            code: "UNAVAILABLE", message: "Free space unknown", details: nil))
        }
      }

    FlutterEventChannel(
      name: "fcr.shop/power_save", binaryMessenger: messenger
    ).setStreamHandler(PowerSaveStreamHandler())

    DeviceApiSetup.setUp(binaryMessenger: messenger, api: IosDeviceApi())
  }
  // #enddocregion engine
}

// #docregion handler
/// Sends `true`/`false` to Dart whenever Low Power Mode changes.
class PowerSaveStreamHandler: NSObject, FlutterStreamHandler {
  private var observer: NSObjectProtocol?

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    events(ProcessInfo.processInfo.isLowPowerModeEnabled)
    observer = NotificationCenter.default.addObserver(
      forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main
    ) { _ in
      events(ProcessInfo.processInfo.isLowPowerModeEnabled)
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    if let observer { NotificationCenter.default.removeObserver(observer) }
    observer = nil
    return nil
  }
}
// #enddocregion handler

// #docregion api
/// The iOS side of the Pigeon `DeviceApi` protocol.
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
}
// #enddocregion api
