import 'dart:io';

import 'package:fcr_code/ch22/app_config.dart';
import 'package:fcr_code/solutions/ch22_solutions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../solutions/ch22/check_permissions.dart';
import '../../tool/check_permissions.dart' show approvedPermissions;

String manifest(List<String> permissions) =>
    '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.example.shop">
${[for (final p in permissions) '  <uses-permission android:name="$p"/>'].join('\n')}
</manifest>''';

void main() {
  group('Exercise 22.1', () {
    // #docregion staging-test
    test('staging must not use localhost', () {
      AppConfig staging(String url) => AppConfig(
        environment: AppEnvironment.staging,
        apiUrl: Uri.parse(url),
        debugTools: true, // allowed: testers use them
      );
      expect(staging('https://staging-api.example.com').allProblems(), []);
      expect(staging('http://localhost:8080').allProblems(), [
        'staging cannot use localhost: testers run it on their own phones',
      ]);
    });

    // Run with: flutter test test/solutions/ch22_solutions_test.dart
    //   --dart-define-from-file=config/staging.json
    test('the configuration of this build has no problems', () {
      expect(AppConfig.fromEnvironment().allProblems(), isEmpty);
    });
    // #enddocregion staging-test
  });

  group('Exercise 22.4', () {
    final approved = parseApproved(File(approvedFile).readAsStringSync());

    // #docregion permissions-test
    test('the file lists the same permissions as Chapter 22', () {
      expect(approved, approvedPermissions);
    });

    test('comments and blank lines are ignored', () {
      expect(parseApproved('# reason\n\na.B # why\n  c.D\n'), {'a.B', 'c.D'});
    });

    test('a permission missing from the file fails the check', () async {
      final dir = await Directory.systemTemp.createTemp('permissions');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/AndroidManifest.xml')
        ..writeAsStringSync(
          manifest([
            'android.permission.INTERNET',
            'android.permission.ACCESS_FINE_LOCATION', // new
            'com.example.shop.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION',
          ]),
        );

      final run = await Process.run('dart', [
        'run',
        'solutions/ch22/check_permissions.dart',
        file.path,
      ], runInShell: true); // finds dart.bat on Windows
      expect(run.exitCode, 1);
      expect(
        run.stderr,
        contains('Not approved: android.permission.ACCESS_FINE_LOCATION'),
      );
    });
    // #enddocregion permissions-test
  });
}
