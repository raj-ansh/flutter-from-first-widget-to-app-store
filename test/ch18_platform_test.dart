import 'package:fcr_code/ch18/device_api.g.dart';
import 'package:fcr_code/ch18/device_channels.dart';
import 'package:fcr_code/ch18/help_center.dart';
import 'package:fcr_code/ch18/platform_actions.dart';
import 'package:fcr_code/ch18/support_page.dart';
import 'package:fcr_code/ch18/support_report.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

final pixel = DeviceInfo(
  manufacturer: 'Google',
  model: 'Pixel 9',
  osName: 'Android',
  osVersion: '16 (API 36)',
  appVersion: '1.0.0',
);

// #docregion fake-api
/// Pigeon generates a plain Dart class, so a test can extend it.
class FakeDeviceApi extends DeviceApi {
  FakeDeviceApi({this.info, this.settingsOpened = true});

  final DeviceInfo? info; // null: behave like a platform without Kotlin
  final bool settingsOpened;

  @override
  Future<DeviceInfo> getDeviceInfo() async =>
      info ?? (throw PlatformException(code: 'channel-error'));

  @override
  Future<bool> openAppSettings() async => settingsOpened;
}

/// The page's view of the two hand-written channels.
class FakeChannels implements DeviceChannels {
  const FakeChannels({this.freeBytes, this.powerSave});

  final int? freeBytes;
  final bool? powerSave;

  @override
  Future<int?> freeDiskSpace() async => freeBytes;

  @override
  Stream<bool> powerSaveMode() =>
      powerSave == null ? const Stream.empty() : Stream.value(powerSave!);
}
// #enddocregion fake-api

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const storage = MethodChannel('fcr.shop/storage');
  const powerSave = EventChannel('fcr.shop/power_save');

  tearDown(() {
    messenger.setMockMethodCallHandler(storage, null);
    messenger.setMockStreamHandler(powerSave, null);
  });

  group('DeviceChannels', () {
    // #docregion method-test
    test('freeDiskSpace asks the native side by method name', () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(storage, (call) async {
        calls.add(call.method);
        return 5 * 1024 * 1024 * 1024; // what Kotlin would send
      });

      expect(await const DeviceChannels().freeDiskSpace(), 5368709120);
      expect(calls, ['getFreeDiskSpace']);
    });

    test('a native error and a missing native side both give null', () async {
      messenger.setMockMethodCallHandler(
        storage,
        (call) async => throw PlatformException(code: 'UNAVAILABLE'),
      );
      expect(await const DeviceChannels().freeDiskSpace(), isNull);

      messenger.setMockMethodCallHandler(storage, null);
      expect(await const DeviceChannels().freeDiskSpace(), isNull);
    });
    // #enddocregion method-test

    // #docregion event-test
    test('powerSaveMode forwards every event and cancels', () async {
      var canceled = false;
      messenger.setMockStreamHandler(
        powerSave,
        MockStreamHandler.inline(
          onListen: (arguments, events) {
            events
              ..success(false)
              ..success(true)
              ..endOfStream();
          },
          onCancel: (_) => canceled = true,
        ),
      );

      expect(await const DeviceChannels().powerSaveMode().toList(), [
        false,
        true,
      ]);
      final subscription = const DeviceChannels().powerSaveMode().listen(
        (_) {},
      );
      await subscription.cancel();
      expect(canceled, isTrue);
    });
    // #enddocregion event-test
  });

  // #docregion pigeon-test
  test('the generated Dart API decodes what the host replies', () async {
    const name = 'dev.flutter.pigeon.fcr_code.DeviceApi.getDeviceInfo';
    const codec = DeviceApi.pigeonChannelCodec;
    messenger.setMockMessageHandler(
      name,
      (message) async => codec.encodeMessage([pixel]), // [result]
    );
    addTearDown(() => messenger.setMockMessageHandler(name, null));

    final info = await DeviceApi().getDeviceInfo();
    expect(info.model, 'Pixel 9');
    expect(info.osVersion, '16 (API 36)');
  });
  // #enddocregion pigeon-test

  test('with no host side, Pigeon throws a channel-error', () {
    expect(
      DeviceApi().getDeviceInfo(),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'channel-error'),
      ),
    );
  });

  group('SupportReport', () {
    test('formatBytes picks a readable unit', () {
      expect(formatBytes(512), '512 B');
      expect(formatBytes(1536), '1.5 KB');
      expect(formatBytes(3 * 1024 * 1024 * 1024), '3.0 GB');
    });

    // #docregion mailto-test
    test('the mailto link keeps spaces as %20, not +', () {
      final report = SupportReport(device: pixel, freeBytes: 2048);
      final uri = report.email('help@example.com');

      expect(uri.scheme, 'mailto');
      expect(uri.path, 'help@example.com');
      expect(uri.query, contains('subject=Help%20with%20my%20order'));
      expect(uri.query, isNot(contains('+')));
      expect(uri.queryParameters['body'], contains('Device: Google Pixel 9'));
      expect(uri.queryParameters['body'], contains('Free space: 2.0 KB'));
    });
    // #enddocregion mailto-test

    test('unknown values say so', () {
      final details = SupportReport(device: pixel).details;
      expect(details, contains('Free space: unknown'));
      expect(details, contains('Power saving: unknown'));
    });
  });

  test('help pages stay in the app; other links leave it', () {
    expect(staysInApp(Uri.parse('file:///android_asset/x.html')), isTrue);
    expect(staysInApp(Uri.parse('about:blank')), isTrue);
    expect(staysInApp(Uri.parse('https://example.com/couriers')), isFalse);
    expect(staysInApp(Uri.parse('mailto:help@example.com')), isFalse);
  });

  group('SupportPage', () {
    late List<Uri> launched;
    late List<ShareParams> shared;
    late bool launchWorks;

    PlatformActions fakeActions({XFile? picked, XFile? lost}) =>
        PlatformActions(
          launch: (uri) async {
            launched.add(uri);
            return launchWorks;
          },
          share: (params) async {
            shared.add(params);
            return const ShareResult('done', ShareResultStatus.success);
          },
          pickPhoto: (source) async => picked,
          recoverPhoto: () async => lost,
        );

    setUp(() {
      launched = [];
      shared = [];
      launchWorks = true;
    });

    Future<void> pumpPage(
      WidgetTester tester, {
      DeviceApi? device,
      DeviceChannels channels = const FakeChannels(
        freeBytes: 3 << 30,
        powerSave: true,
      ),
      PlatformActions? actions,
    }) async {
      tester.view.physicalSize = const Size(1080, 3240); // every tile fits
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: SupportPage(
            device: device ?? FakeDeviceApi(info: pixel),
            channels: channels,
            actions: actions ?? fakeActions(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // #docregion page-test
    testWidgets('shows what the native side reported', (tester) async {
      await pumpPage(tester);

      expect(find.textContaining('Device: Google Pixel 9'), findsOneWidget);
      expect(find.textContaining('Free space: 3.0 GB'), findsOneWidget);
      expect(find.text('Power saving is on'), findsOneWidget);
    });

    testWidgets('Email support launches a filled-in mailto link', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.tap(find.text('Email support'));
      await tester.pump();

      expect(launched.single.scheme, 'mailto');
      expect(
        launched.single.queryParameters['body'],
        contains('Power saving: on'),
      );
    });

    testWidgets('no email app: the address is shown instead', (tester) async {
      launchWorks = false;
      await pumpPage(tester);
      await tester.tap(find.text('Email support'));
      await tester.pump();

      expect(find.textContaining('Write to support@example.com'), findsOne);
    });
    // #enddocregion page-test

    testWidgets('Call us launches a tel: link', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.text('Call us'));
      await tester.pump();

      expect(launched.single.toString(), 'tel:+15555550100');
    });

    testWidgets('a picked photo is shared with the details', (tester) async {
      await pumpPage(
        tester,
        actions: fakeActions(picked: XFile('/tmp/box.jpg', name: 'box.jpg')),
      );
      await tester.tap(find.text('Attach a photo of the item'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose from your photos'));
      await tester.pumpAndSettle();
      expect(find.textContaining('box.jpg'), findsOneWidget);

      await tester.tap(find.text('Share these details'));
      await tester.pump();

      final params = shared.single;
      expect(params.text, contains('App version: 1.0.0'));
      expect(params.files!.single.path, endsWith('box.jpg'));
      expect(params.sharePositionOrigin, isNotNull);
    });

    testWidgets('a photo lost while Android killed the app comes back', (
      tester,
    ) async {
      await pumpPage(
        tester,
        actions: fakeActions(lost: XFile('/tmp/lost.jpg', name: 'lost.jpg')),
      );

      expect(find.textContaining('lost.jpg'), findsOneWidget);
    });

    testWidgets('without a native side the page still works', (tester) async {
      await pumpPage(
        tester,
        device: FakeDeviceApi(),
        channels: const FakeChannels(),
      );

      expect(find.textContaining('Device: ? ?'), findsOneWidget);
      expect(find.textContaining('Free space: unknown'), findsOneWidget);
    });

    testWidgets('App permissions explains itself when settings fail', (
      tester,
    ) async {
      await pumpPage(
        tester,
        device: FakeDeviceApi(info: pixel, settingsOpened: false),
      );
      await tester.tap(find.text('App permissions'));
      await tester.pump();

      expect(find.textContaining('Open your system settings'), findsOne);
    });
  });
}
