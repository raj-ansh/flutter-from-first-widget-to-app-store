// Appendix E, Exercise 18.3: Chapter 18's Pigeon input, with
// getFreeDiskSpace. Generate the files with:
//
//   dart run pigeon --input solutions/ch18/ex3/device_api.dart
//
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/solutions/ch18_device_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut: 'solutions/ch18/ex3/DeviceApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.rajkumarpanda.fcr.fcr_code'),
    swiftOut: 'solutions/ch18/ex3/DeviceApi.g.swift',
    swiftOptions: SwiftOptions(),
    dartPackageName: 'fcr_code',
  ),
)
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

  /// Free bytes on the disk that holds the app's files.
  int getFreeDiskSpace();
}
// #enddocregion api
