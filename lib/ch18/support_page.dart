import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'device_api.g.dart';
import 'device_channels.dart';
import 'help_center.dart';
import 'platform_actions.dart';
import 'support_report.dart';
import 'tutorial_video.dart';

/// The shop's "Help & support" screen: two hand-written channels, one
/// Pigeon API and five plugins behind one ListView.
class SupportPage extends StatefulWidget {
  const SupportPage({
    super.key,
    required this.device,
    this.channels = const DeviceChannels(),
    this.actions = const PlatformActions(),
    this.supportEmail = 'support@example.com',
    this.supportPhone = '+15555550100',
  });

  final DeviceApi device;
  final DeviceChannels channels;
  final PlatformActions actions;
  final String supportEmail;
  final String supportPhone;

  @override
  State<SupportPage> createState() => _SupportPageState();
}

// #docregion state
class _SupportPageState extends State<SupportPage> {
  DeviceInfo? _device;
  int? _freeBytes;
  bool? _powerSave;
  XFile? _photo;
  StreamSubscription<bool>? _powerSaveChanges;

  SupportReport? get _report => switch (_device) {
    final device? => SupportReport(
      device: device,
      freeBytes: _freeBytes,
      powerSave: _powerSave,
    ),
    null => null,
  };

  @override
  void initState() {
    super.initState();
    _powerSaveChanges = widget.channels.powerSaveMode().listen(
      (on) => setState(() => _powerSave = on),
      onError: (Object _) {}, // a native error event: stay "unknown"
    );
    unawaited(_load());
  }

  Future<void> _load() async {
    final (device, free, lost) = await (
      _readDevice(),
      widget.channels.freeDiskSpace(),
      widget.actions.recoverPhoto(),
    ).wait;
    if (!mounted) return;
    setState(() {
      _device = device;
      _freeBytes = free;
      _photo ??= lost;
    });
  }

  Future<DeviceInfo> _readDevice() async {
    try {
      return await widget.device.getDeviceInfo();
    } on PlatformException {
      // No Kotlin or Swift side on this platform (web, desktop, tests).
      return DeviceInfo(
        manufacturer: '?',
        model: '?',
        osName: defaultTargetPlatform.name,
        osVersion: '?',
        appVersion: '?',
      );
    }
  }

  @override
  void dispose() {
    _powerSaveChanges?.cancel(); // runs onCancel on the native side
    super.dispose();
  }
  // #enddocregion state

  // #docregion launch
  Future<void> _emailSupport(SupportReport report) async {
    final opened = await widget.actions.launch(
      report.email(widget.supportEmail),
    );
    if (!opened) _tell('No email app. Write to ${widget.supportEmail}.');
  }

  Future<void> _call() async {
    final uri = Uri(scheme: 'tel', path: widget.supportPhone);
    if (!await widget.actions.launch(uri)) {
      _tell('This device cannot make calls.');
    }
  }
  // #enddocregion launch

  // #docregion photo
  Future<void> _attachPhoto() async {
    final camera =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (camera)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a photo'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from your photos'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final photo = await widget.actions.pickPhoto(source);
    if (photo != null && mounted) setState(() => _photo = photo);
  }
  // #enddocregion photo

  // #docregion share
  Future<void> _share(BuildContext tileContext, SupportReport report) async {
    // iPad shows the share sheet as a popover and needs an anchor.
    final box = tileContext.findRenderObject() as RenderBox?;
    await widget.actions.share(
      ShareParams(
        subject: 'Order help',
        text: report.details,
        files: [?_photo],
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
  // #enddocregion share

  Future<void> _openSettings() async {
    try {
      if (await widget.device.openAppSettings()) return;
    } on PlatformException {
      // fall through to the message
    }
    _tell('Open your system settings and find this app.');
  }

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _push(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final report = _report;
    return Scaffold(
      appBar: AppBar(title: const Text('Help & support')),
      body: report == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                if (_powerSave ?? false)
                  const ListTile(
                    leading: Icon(Icons.battery_saver),
                    title: Text('Power saving is on'),
                    subtitle: Text('Order updates may arrive late.'),
                  ),
                _DeviceCard(details: report.details),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email support'),
                  subtitle: const Text('Your device details are added'),
                  onTap: () => _emailSupport(report),
                ),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Call us'),
                  subtitle: Text(widget.supportPhone),
                  onTap: _call,
                ),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Help center'),
                  onTap: () => _push(
                    HelpCenterPage(openExternally: widget.actions.launch),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.play_circle_outline),
                  title: const Text('Video: how returns work'),
                  onTap: () => _push(TutorialVideoPage(url: sampleClip)),
                ),
                ListTile(
                  leading: const Icon(Icons.add_a_photo_outlined),
                  title: Text(
                    _photo == null
                        ? 'Attach a photo of the item'
                        : 'Photo attached: ${_photo!.name}',
                  ),
                  onTap: _attachPhoto,
                ),
                Builder(
                  builder: (tileContext) => ListTile(
                    leading: const Icon(Icons.share_outlined),
                    title: const Text('Share these details'),
                    onTap: () => _share(tileContext, report),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('App permissions'),
                  subtitle: const Text("Open this app's system settings"),
                  onTap: _openSettings,
                ),
              ],
            ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.details});

  final String details;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.all(16),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your device', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(details),
        ],
      ),
    ),
  );
}

/// The catalog entry: the real Pigeon API, channels and plugins.
class SupportDemo extends StatelessWidget {
  const SupportDemo({super.key});

  @override
  Widget build(BuildContext context) => SupportPage(device: DeviceApi());
}
