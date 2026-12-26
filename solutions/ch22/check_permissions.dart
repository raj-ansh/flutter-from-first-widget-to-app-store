// Appendix E, Exercise 22.4: Chapter 22's permission check, with the
// approved permissions in a file that reviewers see in pull requests:
//   dart run solutions/ch22/check_permissions.dart [manifest]
import 'dart:io';

import 'package:xml/xml.dart';

import '../../tool/check_permissions.dart' show permissionsIn, releaseManifest;

const approvedFile = 'solutions/ch22/approved_permissions.txt';

// #docregion approved
/// The permissions in an approved-permissions file: one per line, with
/// comments after `#` and blank lines ignored.
Set<String> parseApproved(String text) => {
  for (final line in text.split('\n'))
    if (line.split('#').first.trim() case final name when name.isNotEmpty) name,
};

/// Permissions in [found] that are not in [approved], ignoring the ones
/// that Android and AndroidX define for the app itself.
Set<String> notApproved(
  Set<String> found,
  Set<String> approved, {
  String? package,
}) => {
  for (final permission in found)
    if (!approved.contains(permission) &&
        !(package != null && permission.startsWith('$package.')))
      permission,
};
// #enddocregion approved

// #docregion main
void main(List<String> args) {
  final xml = File(args.isEmpty ? releaseManifest : args.single)
      .readAsStringSync();
  final approved = parseApproved(File(approvedFile).readAsStringSync());
  final package = XmlDocument.parse(xml).rootElement.getAttribute('package');
  final found = permissionsIn(xml);

  // An approved permission that the app no longer uses is not an error,
  // but the list should shrink with the app.
  for (final unused in approved.difference(found)) {
    stdout.writeln('Approved but not used: $unused');
  }
  final extra = notApproved(found, approved, package: package);
  if (extra.isNotEmpty) {
    stderr.writeln('Not approved: ${extra.join(', ')}');
    stderr.writeln('Add them to $approvedFile if they are intended.');
    exit(1);
  }
  stdout.writeln('${found.length} permissions, all approved.');
}
// #enddocregion main
