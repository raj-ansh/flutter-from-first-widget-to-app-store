import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

// #docregion actions
/// The plugin calls the support screen makes, kept as plain functions
/// so that a test can replace any of them with a fake.
class PlatformActions {
  const PlatformActions({
    this.launch = _launch,
    this.share = _share,
    this.pickPhoto = _pickPhoto,
    this.recoverPhoto = _recoverPhoto,
  });

  final Future<bool> Function(Uri uri) launch;
  final Future<ShareResult> Function(ShareParams params) share;
  final Future<XFile?> Function(ImageSource source) pickPhoto;
  final Future<XFile?> Function() recoverPhoto;
}

/// Opens [uri] in another app. False when no app can handle it.
Future<bool> _launch(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}

Future<ShareResult> _share(ShareParams params) =>
    SharePlus.instance.share(params);

Future<XFile?> _pickPhoto(ImageSource source) => ImagePicker().pickImage(
  source: source,
  maxWidth: 1600, // a support photo, not a poster
  imageQuality: 85,
);
// #enddocregion actions

// #docregion lost
/// Android may destroy the app while the camera or gallery is open.
/// The photo then arrives on the next launch instead of from
/// pickImage(); ask for it once, early.
Future<XFile?> _recoverPhoto() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return null;
  }
  final lost = await ImagePicker().retrieveLostData();
  return lost.isEmpty ? null : lost.file;
}
// #enddocregion lost
