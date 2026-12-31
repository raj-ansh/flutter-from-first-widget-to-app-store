import 'dart:io';

import 'package:fcr_code/ch15/data/orders_api.dart';
import 'package:fcr_code/ch16/api_exception.dart';
import 'package:fcr_code/ch17/cached_orders_api.dart';
import 'package:fcr_code/ch17/json_file_store.dart';
import 'package:fcr_code/ch17/orders_database.dart';
import 'package:fcr_code/ch17/settings_app.dart';
import 'package:fcr_code/ch17/settings_store.dart';
import 'package:fcr_code/ch17/token_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const ada = {'id': 1, 'customer': 'Ada', 'total': 999, 'status': 'open'};
const bob = {'id': 2, 'customer': 'Bob', 'total': 2500, 'status': 'open'};

/// A service whose answers the tests control.
class ScriptedApi implements OrdersApi {
  List<Map<String, Object?>> orders = [ada, bob];
  ApiException? failure;
  final updates = <(int, String)>[];

  @override
  Future<List<Map<String, Object?>>> getOrders() async {
    if (failure case final e?) throw e;
    return orders;
  }

  @override
  Future<void> updateStatus(int id, String status) async {
    if (failure case final e?) throw e;
    updates.add((id, status));
  }
}

void main() {
  // #docregion prefs-setup
  setUp(() {
    // Every test starts with empty, in-memory preferences.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  // #enddocregion prefs-setup

  group('SettingsStore', () {
    test('defaults, then remembers what was saved', () async {
      final store = SettingsStore();
      expect(await store.themeMode(), ThemeMode.system);
      expect(await store.onboardingDone(), isFalse);

      await store.setThemeMode(ThemeMode.dark);
      await store.setOnboardingDone();

      final later = SettingsStore(); // as after a restart
      expect(await later.themeMode(), ThemeMode.dark);
      expect(await later.onboardingDone(), isTrue);
    });

    test('an unknown saved value falls back to the default', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({'theme_mode': 'sepia'});
      expect(await SettingsStore().themeMode(), ThemeMode.system);
    });

    test('clear() removes only the settings keys', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({
            'theme_mode': 'dark',
            'other': 'kept',
          });
      await SettingsStore().clear();
      expect(await SettingsStore().themeMode(), ThemeMode.system);
      final other = await SharedPreferencesAsync().getString('other');
      expect(other, 'kept');
    });
  });

  // #docregion app-test
  testWidgets('onboarding once, theme kept after restart', (tester) async {
    Future<AppSettings> start() async {
      final settings = AppSettings(SettingsStore());
      await tester.runAsync(settings.load); // real async plugin work
      await tester.pumpWidget(SettingsApp(settings: settings));
      await tester.pump();
      return settings;
    }

    await start();
    expect(find.text('Skip'), findsOneWidget); // first launch
    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Dark'));
    await tester.pump();

    final restarted = await start(); // same storage, new app
    expect(find.text('Shop settings'), findsOneWidget); // no onboarding
    expect(restarted.themeMode, ThemeMode.dark);
  });
  // #enddocregion app-test

  group('JsonFileStore', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('ch17'));
    tearDown(() => dir.delete(recursive: true));

    // #docregion file-test
    test('writes, reads, and survives a damaged file', () async {
      final store = JsonFileStore('draft.json', directory: () async => dir);
      expect(await store.read(), isNull);

      await store.write({'customer': 'Ada', 'items': 2});
      expect(await store.read(), {'customer': 'Ada', 'items': 2});
      expect(File('${dir.path}/draft.json.tmp').existsSync(), isFalse);

      File('${dir.path}/draft.json').writeAsStringSync('{"customer": "Ad');
      expect(await store.read(), isNull); // no exception
    });
    // #enddocregion file-test

    test('delete() removes the file', () async {
      final store = JsonFileStore('draft.json', directory: () async => dir);
      await store.write({'a': 1});
      await store.delete();
      expect(await store.read(), isNull);
      await store.delete(); // deleting twice is fine
    });
  });

  group('TokenStore and AuthClient', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    // #docregion token-test
    test('adds the token, and forgets it after a 401', () async {
      final tokens = TokenStore();
      await tokens.save('abc123');
      final seen = <String?>[];
      final client = AuthClient(
        MockClient((request) async {
          seen.add(request.headers['Authorization']);
          return http.Response('', seen.length == 1 ? 200 : 401);
        }),
        tokens,
      );

      await client.get(Uri.parse('https://api.example.com/orders'));
      await client.get(Uri.parse('https://api.example.com/orders'));
      await client.get(Uri.parse('https://api.example.com/orders'));

      expect(seen, ['Bearer abc123', 'Bearer abc123', null]);
      expect(await tokens.read(), isNull);
    });
    // #enddocregion token-test
  });

  group('OrdersDatabase', () {
    late Directory dir;
    late DatabaseFactory factory;

    // #docregion db-setup
    setUp(() async {
      sqfliteFfiInit(); // SQLite on the computer running the tests
      factory = databaseFactoryFfi;
      dir = await Directory.systemTemp.createTemp('ch17db');
      await factory.setDatabasesPath(dir.path);
    });
    // #enddocregion db-setup
    tearDown(() => dir.delete(recursive: true));

    test('replaces, queries and updates orders', () async {
      final db = await OrdersDatabase.open(factory: factory);
      expect(await db.cachedAt(), isNull);

      await db.replaceAll([bob, ada]);
      expect(await db.all(), [ada, bob]); // ordered by id
      expect(await db.cachedAt(), isNotNull);

      await db.updateStatus(2, 'shipped');
      expect(await db.withStatus('open'), [ada]);

      await db.replaceAll([ada]);
      expect(await db.all(), [ada]);
      await db.close();
    });

    test('a status with a quote cannot break the query', () async {
      final db = await OrdersDatabase.open(factory: factory);
      await db.replaceAll([ada]);
      expect(await db.withStatus("open' OR '1'='1"), isEmpty);
      await db.close();
    });

    // #docregion migration-test
    test('upgrades a version 1 database and keeps its rows', () async {
      // Create the database as version 1 of the app did.
      final v1 = await factory.openDatabase(
        '${dir.path}/orders.db',
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute(
            'CREATE TABLE orders (id INTEGER PRIMARY KEY, '
            'customer TEXT NOT NULL, total INTEGER NOT NULL, '
            'status TEXT NOT NULL)',
          ),
        ),
      );
      await v1.insert('orders', ada);
      await v1.close();

      final db = await OrdersDatabase.open(factory: factory);

      expect(await db.all(), [ada]); // the old row survived
      await db.replaceAll([bob]); // and the new column works
      expect(await db.cachedAt(), isNotNull);
      await db.close();
    });
    // #enddocregion migration-test

    // #docregion cache-test
    test('CachedOrdersApi falls back to the cache when offline', () async {
      final db = await OrdersDatabase.open(factory: factory);
      final remote = ScriptedApi();
      final api = CachedOrdersApi(remote, db);

      expect(await api.getOrders(), [ada, bob]); // online: saved

      remote.failure = const NetworkException('offline');
      expect(await api.getOrders(), [ada, bob]); // offline: from cache

      remote.failure = const HttpStatusException(403);
      await expectLater(api.getOrders(), throwsA(isA<HttpStatusException>()));
      await db.close();
    });
    // #enddocregion cache-test

    test('an empty cache does not hide the error', () async {
      final db = await OrdersDatabase.open(factory: factory);
      final api = CachedOrdersApi(
        ScriptedApi()..failure = const ApiTimeoutException(),
        db,
      );
      await expectLater(api.getOrders(), throwsA(isA<ApiTimeoutException>()));
      await db.close();
    });

    test('updates reach the cache only after the server', () async {
      final db = await OrdersDatabase.open(factory: factory);
      final remote = ScriptedApi();
      final api = CachedOrdersApi(remote, db);
      await api.getOrders();

      await api.updateStatus(1, 'shipped');
      expect(remote.updates, [(1, 'shipped')]);
      expect(await db.withStatus('shipped'), hasLength(1));

      remote.failure = const NetworkException('offline');
      await expectLater(
        api.updateStatus(2, 'shipped'),
        throwsA(isA<NetworkException>()),
      );
      expect(await db.withStatus('shipped'), hasLength(1)); // unchanged
      await db.close();
    });
  });
}
