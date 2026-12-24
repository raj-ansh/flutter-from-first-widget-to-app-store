// Calls Chapter 18's Kotlin and Swift code for real. Run it on an Android
// emulator and an iOS simulator:
//   flutter test integration_test/native_code_test.dart
// #docregion native
import 'dart:io';

import 'package:fcr_code/ch18/device_api.g.dart';
import 'package:fcr_code/ch18/device_channels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final onPhone = Platform.isAndroid || Platform.isIOS;

  group('native code', skip: !onPhone, () {
    testWidgets('the Pigeon host API returns device information', (
      tester,
    ) async {
      final info = await DeviceApi().getDeviceInfo();

      expect(
        info.osName,
        Platform.isAndroid ? 'Android' : anyOf('iOS', 'iPadOS'),
      );
      expect(info.osVersion, isNotEmpty);
      expect(info.appVersion, '1.0.0'); // version in pubspec.yaml
    });

    testWidgets('the method channel reports free disk space', (tester) async {
      final bytes = await const DeviceChannels().freeDiskSpace();

      expect(bytes, isNotNull); // null would mean MissingPluginException
      expect(bytes, greaterThan(0));
    });
  });
}
// #enddocregion native
