import 'package:fcr_code/ch18/platform_actions.dart';
import 'package:fcr_code/solutions/ch18_device_api.g.dart' as pigeon;
import 'package:fcr_code/solutions/ch18_solutions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Exercise 18.3: a fake of the generated API. No channel names, no
/// codec: just a subclass that overrides one method.
class FakeDeviceApi extends pigeon.DeviceApi {
  FakeDeviceApi(this.freeBytes);

  final int? freeBytes;

  @override
  Future<int> getFreeDiskSpace() async =>
      freeBytes ?? (throw PlatformException(code: 'UNAVAILABLE'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Exercise 18.1', () {
    const device = MethodChannel('fcr.shop/device');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(device, null));

    // #docregion battery-test
    test('batteryLevel asks the native side by method name', () async {
      messenger.setMockMethodCallHandler(device, (call) async {
        return call.method == 'getBatteryLevel' ? 87 : null;
      });
      expect(await const DeviceChannel().batteryLevel(), 87);
    });

    test('an unknown level is null', () async {
      // Kotlin answers null where BatteryManager has no value.
      messenger.setMockMethodCallHandler(device, (call) async => null);
      expect(await const DeviceChannel().batteryLevel(), isNull);
      // No native side at all: web, desktop, or a typo in the name.
      messenger.setMockMethodCallHandler(device, null);
      expect(await const DeviceChannel().batteryLevel(), isNull);
    });
    // #enddocregion battery-test

    testWidgets('the card shows the level or "Unknown"', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: BatteryLine(level: 87))),
      );
      expect(find.text('87%'), findsOneWidget);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: BatteryLine(level: null))),
      );
      expect(find.text('Unknown'), findsOneWidget);
    });
  });

  group('Exercise 18.2', () {
    // #docregion sms-test
    test('the sms: link encodes the message with %20', () {
      final uri = smsUri('+15555550100', 'Hi, need help & a refund?');
      expect(
        uri.toString(),
        'sms:+15555550100?body=Hi%2C%20need%20help%20%26%20a%20refund%3F',
      );
      // Decoded, the message is exactly what we wrote.
      expect(uri.queryParameters['body'], 'Hi, need help & a refund?');
    });

    testWidgets('the tile launches the link', (tester) async {
      Uri? launched;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageUsTile(
              number: '+15555550100',
              actions: PlatformActions(
                launch: (uri) async {
                  launched = uri;
                  return true;
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Message us'));
      await tester.pump();
      expect(launched?.scheme, 'sms');
      expect(launched?.path, '+15555550100');
    });
    // #enddocregion sms-test

    testWidgets('without a messaging app, the number is shown', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageUsTile(
              number: '+15555550100',
              actions: PlatformActions(launch: (_) async => false),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Message us'));
      await tester.pump();
      expect(
        find.text('No messaging app. Text us at +15555550100.'),
        findsOneWidget,
      );
    });
  });

  group('Exercise 18.3', () {
    // #docregion pigeon-test
    test('free space comes from the generated API', () async {
      expect(
        await describeFreeSpace(FakeDeviceApi(12300000000)),
        '12.3 GB free',
      );
      expect(await describeFreeSpace(FakeDeviceApi(null)), isNull);
    });
    // #enddocregion pigeon-test
  });
}
