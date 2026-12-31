import 'dart:io';

import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/ch15/data/orders_api.dart';
import 'package:fcr_code/ch16/api_exception.dart';
import 'package:fcr_code/ch17/orders_database.dart';
import 'package:fcr_code/ch17/settings_store.dart';
import 'package:fcr_code/ch17/token_store.dart';
import 'package:fcr_code/solutions/ch17_solutions.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const ada = {'id': 1, 'customer': 'Ada', 'total': 999, 'status': 'open'};
const bob = {'id': 2, 'customer': 'Bob', 'total': 2500, 'status': 'open'};

/// A server the tests can switch off.
class SwitchableApi implements OrdersApi {
  final orders = [
    {...ada},
    {...bob},
  ];
  bool offline = false;
  final received = <(int, String)>[];

  void _check() {
    if (offline) throw const NetworkException('offline');
  }

  @override
  Future<List<Map<String, Object?>>> getOrders() async {
    _check();
    return [
      for (final o in orders) {...o},
    ];
  }

  @override
  Future<void> updateStatus(int id, String status) async {
    _check();
    received.add((id, status));
    orders.firstWhere((o) => o['id'] == id)['status'] = status;
  }
}

void main() {
  late Directory dir;
  late DatabaseFactory factory;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    FlutterSecureStorage.setMockInitialValues({});
    sqfliteFfiInit();
    factory = databaseFactoryFfi;
    dir = await Directory.systemTemp.createTemp('ch17solutions');
    await factory.setDatabasesPath(dir.path);
  });

  tearDown(() => dir.delete(recursive: true));

  // #docregion search-test
  testWidgets('the last search is back when the page opens', (tester) async {
    final store = SearchSettingsStore();
    Future<List<Product>> search(String query) async => [
      for (final p in sampleProducts)
        if (p.name.toLowerCase().contains(query)) p,
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: RememberingSearchPage(search: search, store: store),
      ),
    );
    await tester.enterText(find.byType(TextField), 'key');
    await tester.pump(const Duration(milliseconds: 300)); // the debounce
    expect(await store.lastSearch(), 'key');

    // "Restart": a new page, with a new store over the same preferences.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        home: RememberingSearchPage(
          search: search,
          store: SearchSettingsStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'key'), findsOneWidget);
    expect(find.text('Mechanical Keyboard'), findsOneWidget);
  });

  test('clear() forgets the search too', () async {
    final store = SearchSettingsStore();
    await store.setLastSearch('gift for Sam');
    await store.clear();
    expect(await store.lastSearch(), isNull);
  });
  // #enddocregion search-test

  // #docregion sign-out-test
  test('signing out leaves no data behind', () async {
    final tokens = TokenStore();
    final settings = SearchSettingsStore();
    final db = await OrdersDatabase.open(factory: factory);
    addTearDown(db.close);
    await tokens.save('secret-token');
    await settings.setThemeMode(ThemeMode.dark);
    await settings.setLastSearch('earbuds');
    await db.replaceAll([ada, bob]);

    final session = AccountSession(
      tokens: tokens,
      settings: settings,
      orders: db,
    );
    await session.signOut();

    expect(session.signedIn, isFalse);
    expect(await tokens.read(), isNull);
    expect(await settings.themeMode(), ThemeMode.system);
    expect(await settings.lastSearch(), isNull);
    expect(await db.all(), isEmpty);
  });
  // #enddocregion sign-out-test

  testWidgets('signing out shows the sign-in page', (tester) async {
    final db = (await tester.runAsync(
      () => OrdersDatabase.open(factory: factory),
    ))!;
    final session = AccountSession(
      tokens: TokenStore(),
      settings: SettingsStore(),
      orders: db,
    );
    await tester.pumpWidget(MaterialApp(home: SessionGate(session: session)));
    expect(find.text('Orders'), findsOneWidget);

    await tester.runAsync(session.signOut);
    await tester.pump();
    expect(find.text('Sign in'), findsNWidgets(2)); // title and button
    await tester.runAsync(db.close);
  });

  group('Exercise 17.5', () {
    late SwitchableApi api;
    late OrdersDatabase db;
    late OfflineOrders orders;

    setUp(() async {
      api = SwitchableApi();
      db = await OrdersDatabase.open(factory: factory);
      orders = OfflineOrders(api, db);
    });

    tearDown(() => db.close());

    // #docregion offline-test
    test('offline, the cached orders come with their time', () async {
      final online = await orders.load();
      expect(online.fromCache, isFalse);

      api.offline = true;
      final offline = await orders.load();
      expect(offline.fromCache, isTrue);
      expect(offline.orders, online.orders);
      expect(offline.cachedAt, online.cachedAt);
    });

    test('changes made offline are sent when the server is back', () async {
      await orders.load();
      api.offline = true;

      expect(await orders.updateStatus(1, 'shipped'), isTrue); // queued
      expect(await orders.updateStatus(2, 'shipped'), isTrue);
      expect(await orders.updateStatus(2, 'delivered'), isTrue);
      // The device shows the changes at once.
      final cached = await orders.load();
      expect(
        [for (final o in cached.orders) o['status']],
        ['shipped', 'delivered'],
      );
      expect(await orders.pending(), {1: 'shipped', 2: 'delivered'});

      api.offline = false;
      final fresh = await orders.load();
      // Only the latest change of order 2 was sent, in order.
      expect(api.received, [(1, 'shipped'), (2, 'delivered')]);
      expect(await orders.pending(), isEmpty);
      expect(fresh.fromCache, isFalse);
      expect(fresh.orders.last['status'], 'delivered');
    });

    test('the queue survives a restart', () async {
      await orders.load();
      api.offline = true;
      await orders.updateStatus(1, 'shipped');

      final restarted = OfflineOrders(api, db); // new object, same device
      expect(await restarted.pending(), {1: 'shipped'});
    });
    // #enddocregion offline-test

    testWidgets('the banner shows the time of the saved orders', (
      tester,
    ) async {
      await tester.runAsync(orders.load);
      api.offline = true;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: OfflineOrdersScreen(orders: orders)),
        ),
      );
      // The database works on real threads: give it real time.
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      expect(
        find.textContaining('Offline, showing orders from '),
        findsOneWidget,
      );
    });
  });
}
