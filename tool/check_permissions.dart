// Checks the permissions in a merged Android manifest against a list of
// approved ones (Chapter 22). After a release build:
//   dart run tool/check_permissions.dart [manifest]
import 'dart:io';

import 'package:xml/xml.dart';

// #docregion check
/// The permissions this app is allowed to ask for. A new one must be
/// added here on purpose, after checking what the store requires for it.
const approvedPermissions = {
  'android.permission.INTERNET', // Chapter 16
  'android.permission.CAMERA', // Chapter 18, the camera plugin
  // The camera plugin, only up to Android 9 (maxSdkVersion 28).
  'android.permission.READ_EXTERNAL_STORAGE',
  'android.permission.WRITE_EXTERNAL_STORAGE',
  // video_player's media library (androidx.media3).
  'android.permission.ACCESS_NETWORK_STATE',
  'android.permission.WAKE_LOCK',
};

/// Every `<uses-permission>` in a manifest, including those that plugins
/// and libraries added when the manifests were merged.
Set<String> permissionsIn(String manifestXml) {
  final manifest = XmlDocument.parse(manifestXml).rootElement;
  return {
    for (final element in manifest.childElements)
      if (element.name.local.startsWith('uses-permission'))
        ?element.getAttribute('android:name'),
  };
}

/// Permissions in [found] that are not approved, ignoring the ones that
/// Android and AndroidX define for the app itself.
Set<String> unexpected(Set<String> found, {String? package}) => {
  for (final permission in found)
    if (!approvedPermissions.contains(permission) &&
        !(package != null && permission.startsWith('$package.')))
      permission,
};
// #enddocregion check

/// Where Android Gradle Plugin 9 writes the merged release manifest.
const releaseManifest =
    'build/app/intermediates/merged_manifest/release/'
    'processReleaseMainManifest/AndroidManifest.xml';

void main(List<String> args) {
  final xml = File(args.isEmpty ? releaseManifest : args.single)
      .readAsStringSync();
  final package = XmlDocument.parse(xml).rootElement.getAttribute('package');
  final found = permissionsIn(xml);
  for (final permission in found.toList()..sort()) {
    stdout.writeln(permission);
  }
  final extra = unexpected(found, package: package);
  if (extra.isNotEmpty) {
    stderr.writeln('Not approved: ${extra.join(', ')}');
    exit(1);
  }
}
