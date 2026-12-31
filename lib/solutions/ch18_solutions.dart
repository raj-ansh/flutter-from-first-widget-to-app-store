import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ch18/platform_actions.dart';
import 'ch18_device_api.g.dart' as pigeon;

// Exercise 18.1 ---------------------------------------------------------

// #docregion device-channel
/// Chapter 18's channel, renamed: it is about the device now, not only
/// its storage.
class DeviceChannel {
  const DeviceChannel();

  static const _device = MethodChannel('fcr.shop/device');

  Future<int?> freeDiskSpace() => _ask('getFreeDiskSpace');

  /// The charge in percent, 0 to 100, or null where it is unknown (a
  /// desktop, an emulator without a battery, or an older Android).
  Future<int?> batteryLevel() => _ask('getBatteryLevel');

  Future<int?> _ask(String method) async {
    try {
      return await _device.invokeMethod<int>(method);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('$method failed: ${e.code} ${e.message}');
      return null;
    }
  }
}
// #enddocregion device-channel

/// The device card's new line.
class BatteryLine extends StatelessWidget {
  const BatteryLine({super.key, required this.level});

  final int? level;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.battery_std),
    title: const Text('Battery level'),
    trailing: Text(level == null ? 'Unknown' : '$level%'),
  );
}

// Exercise 18.2 ---------------------------------------------------------

// #docregion sms
/// An sms: link with a prefilled message. Like the mailto: link in
/// Chapter 18, the query is encoded by hand: queryParameters would turn
/// spaces into "+", which messaging apps show as they are.
Uri smsUri(String number, String body) => Uri(
  scheme: 'sms',
  path: number,
  query: 'body=${Uri.encodeComponent(body)}',
);

class MessageUsTile extends StatelessWidget {
  const MessageUsTile({
    super.key,
    required this.number,
    this.actions = const PlatformActions(),
  });

  final String number;
  final PlatformActions actions;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.sms_outlined),
    title: const Text('Message us'),
    onTap: () async {
      final messenger = ScaffoldMessenger.of(context);
      final uri = smsUri(number, 'Hello, I need help with my order.');
      if (!await actions.launch(uri)) {
        messenger.showSnackBar(
          SnackBar(content: Text('No messaging app. Text us at $number.')),
        );
      }
    },
  );
}
// #enddocregion sms

// Exercise 18.3 ---------------------------------------------------------

// #docregion free-space
/// "12.3 GB free", or null when the platform cannot tell.
Future<String?> describeFreeSpace(pigeon.DeviceApi api) async {
  try {
    final bytes = await api.getFreeDiskSpace();
    return '${(bytes / 1e9).toStringAsFixed(1)} GB free';
  } on PlatformException {
    return null;
  }
}
// #enddocregion free-space
