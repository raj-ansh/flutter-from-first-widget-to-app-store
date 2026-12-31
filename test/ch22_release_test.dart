import 'package:fcr_code/ch22/app_config.dart';
import 'package:fcr_code/ch22/build_info_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../tool/check_permissions.dart';

void main() {
  group('AppConfig', () {
    test(
      'defaults to the development settings',
      () {
        final config = AppConfig.fromEnvironment();
        expect(config.environment, AppEnvironment.dev);
        expect(config.apiUrl, Uri.parse('http://localhost:8080'));
      },
      skip: const bool.hasEnvironment('APP_ENV')
          ? 'a config file was given'
          : null,
    );

    // #docregion this-build
    // CI runs this with every configuration file:
    //   flutter test test/ch22_release_test.dart \
    //     --dart-define-from-file=config/prod.json
    test('the configuration of this build has no problems', () {
      expect(AppConfig.fromEnvironment().problems(), isEmpty);
    });
    // #enddocregion this-build

    // #docregion problems-test
    test('a production build with development settings is refused', () {
      final config = AppConfig(
        environment: AppEnvironment.prod,
        apiUrl: Uri.parse('http://localhost:8080'),
        debugTools: true,
      );
      expect(config.problems(), [
        'production must use https, not http',
        'production cannot use localhost',
        'production must not show debug tools',
      ]);
    });
    // #enddocregion problems-test

    test('a correct production build has no problems', () {
      final config = AppConfig(
        environment: AppEnvironment.prod,
        apiUrl: Uri.parse('https://api.example.com'),
        debugTools: false,
      );
      expect(config.problems(), isEmpty);
    });
  });

  test('the version label combines name and number', () {
    expect(appVersionLabel(name: '1.4.0', number: '37'), '1.4.0 (37)');
    expect(appVersionLabel(name: '1.4.0', number: null), '1.4.0');
    expect(appVersionLabel(name: null, number: null), 'unknown version');
  });

  testWidgets('the page lists the settings and the problems', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BuildInfoPage(
          config: AppConfig(
            environment: AppEnvironment.prod,
            apiUrl: Uri.parse('http://api.example.com'),
            debugTools: false,
          ),
        ),
      ),
    );
    expect(find.text('prod'), findsOneWidget);
    expect(find.text('http://api.example.com'), findsOneWidget);
    expect(find.text('production must use https, not http'), findsOneWidget);
  });

  group('merged manifest', () {
    // #docregion manifest-test
    const manifest = '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.example.shop">
  <uses-permission android:name="android.permission.INTERNET"/>
  <uses-permission android:name="android.permission.CAMERA"/>
  <uses-permission android:name="android.permission.READ_CONTACTS"/>
  <uses-permission-sdk-23 android:name="android.permission.READ_PHONE_STATE"/>
  <uses-permission
      android:name="com.example.shop.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION"/>
  <application android:label="Shop"/>
</manifest>''';

    test('finds every uses-permission element', () {
      expect(permissionsIn(manifest), hasLength(5));
    });

    test('reports permissions that nobody approved', () {
      final found = permissionsIn(manifest);
      expect(unexpected(found, package: 'com.example.shop'), {
        'android.permission.READ_CONTACTS',
        'android.permission.READ_PHONE_STATE',
      });
    });
    // #enddocregion manifest-test
  });
}
