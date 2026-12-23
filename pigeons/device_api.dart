// Pigeon input for Chapter 18. Regenerate the Dart, Kotlin and Swift
// files after any change:
//
//   dart run pigeon --input pigeons/device_api.dart
//
// #docregion config
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/ch18/device_api.g.dart',
    dartOptions: DartOptions(),
    // #enddocregion config
    // Pigeon reads this file without running it, so the path must be a
    // single string literal (no `+`, no adjacent strings, no constants).
    kotlinOut:
        'android/app/src/main/kotlin/com/rajkumarpanda/fcr/fcr_code/DeviceApi.g.kt',
    // #docregion config
    kotlinOptions: KotlinOptions(package: 'com.rajkumarpanda.fcr.fcr_code'),
    swiftOut: 'ios/Runner/DeviceApi.g.swift',
    swiftOptions: SwiftOptions(),
    dartPackageName: 'fcr_code',
  ),
)
// #enddocregion config
// #docregion api
/// What the support screen needs to know about the phone.
class DeviceInfo {
  DeviceInfo({
    required this.manufacturer,
    required this.model,
    required this.osName,
    required this.osVersion,
    required this.appVersion,
  });

  String manufacturer;
  String model;
  String osName;
  String osVersion;
  String appVersion;
}

/// Implemented in Kotlin and Swift; called from Dart.
@HostApi()
abstract class DeviceApi {
  DeviceInfo getDeviceInfo();

  /// Opens the system settings page for this app; false if it can't.
  bool openAppSettings();
}
// #enddocregion api
