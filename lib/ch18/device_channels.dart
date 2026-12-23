import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// #docregion channels
/// Dart's side of two hand-written channels. The names must match the
/// strings in MainActivity.kt and AppDelegate.swift exactly.
class DeviceChannels {
  const DeviceChannels();

  static const _storage = MethodChannel('fcr.shop/storage');
  static const _powerSave = EventChannel('fcr.shop/power_save');

  /// Free bytes on the disk that holds the app's files, or null when
  /// this platform has no answer.
  Future<int?> freeDiskSpace() async {
    try {
      return await _storage.invokeMethod<int>('getFreeDiskSpace');
    } on MissingPluginException {
      return null; // web, desktop, or a channel name typo
    } on PlatformException catch (e) {
      debugPrint('getFreeDiskSpace failed: ${e.code} ${e.message}');
      return null;
    }
  }

  /// Battery Saver (Android) or Low Power Mode (iOS): the current value
  /// first, then every change.
  Stream<bool> powerSaveMode() =>
      _powerSave.receiveBroadcastStream().map((event) => event as bool);
}
// #enddocregion channels
