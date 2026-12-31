import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ch06/product.dart';
import '../ch15/data/orders_api.dart';
import '../ch16/api_exception.dart';
import '../ch16/product_search.dart' show SearchFunction;
import '../ch17/orders_database.dart';
import '../ch17/settings_store.dart';
import '../ch17/token_store.dart';

// Exercise 17.1 ---------------------------------------------------------

// #docregion search-store
/// Chapter 17's settings, plus the last search.
class SearchSettingsStore extends SettingsStore {
  SearchSettingsStore([super.prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;
  static const _lastSearchKey = 'last_search';

  Future<String?> lastSearch() => _prefs.getString(_lastSearchKey);

  /// An empty query removes the saved one.
  Future<void> setLastSearch(String query) => query.isEmpty
      ? _prefs.remove(_lastSearchKey)
      : _prefs.setString(_lastSearchKey, query);

  /// A search can reveal private things: forget it with the rest.
  @override
  Future<void> clear() async {
    await super.clear();
    await _prefs.remove(_lastSearchKey);
  }
}
// #enddocregion search-store

/// Chapter 16's search page, simplified, with a remembered query.
class RememberingSearchPage extends StatefulWidget {
  const RememberingSearchPage({
    super.key,
    required this.search,
    required this.store,
  });

  final SearchFunction search;
  final SearchSettingsStore store;

  @override
  State<RememberingSearchPage> createState() => _RememberingSearchPageState();
}

class _RememberingSearchPageState extends State<RememberingSearchPage> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<Product>? _results;
  int _latest = 0;

  // #docregion restore
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final saved = await widget.store.lastSearch();
    // The user may have started typing while we read the device.
    if (!mounted || saved == null || _controller.text.isNotEmpty) return;
    _controller.text = saved;
    unawaited(_search(saved));
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final query = text.trim();
      unawaited(widget.store.setLastSearch(query));
      unawaited(_search(query));
    });
  }
  // #enddocregion restore

  Future<void> _search(String query) async {
    final request = ++_latest;
    if (query.isEmpty) {
      setState(() => _results = null);
      return;
    }
    final products = await widget.search(query);
    if (!mounted || request != _latest) return;
    setState(() => _results = products);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Search products',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _onChanged,
            ),
          ),
          Expanded(
            child: results == null
                ? const Center(child: Text('Type to search'))
                : ListView(
                    children: [
                      for (final p in results) ListTile(title: Text(p.name)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// Exercise 17.3 ---------------------------------------------------------

// #docregion session
/// Whether someone is signed in, and everything to forget when they
/// sign out.
class AccountSession extends ChangeNotifier {
  AccountSession({
    required TokenStore tokens,
    required SettingsStore settings,
    required OrdersDatabase orders,
    bool signedIn = true,
  }) : _tokenStore = tokens,
       _settingsStore = settings,
       _ordersCache = orders,
       _isSignedIn = signedIn;

  final TokenStore _tokenStore;
  final SettingsStore _settingsStore;
  final OrdersDatabase _ordersCache;
  bool _isSignedIn;

  bool get signedIn => _isSignedIn;

  void signIn() {
    _isSignedIn = true;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      // The token first: from now on, no request is made in the user's
      // name, even if clearing the rest fails.
      await _tokenStore.clear();
      await Future.wait([
        _settingsStore.clear(),
        _ordersCache.replaceAll(const []), // an empty list empties the cache
      ]);
    } finally {
      // Whatever happened, the user must not stay signed in.
      _isSignedIn = false;
      notifyListeners();
    }
  }
}

/// Shows the sign-in page or the app, depending on the session. Nothing
/// navigates: signing out changes the state, and this widget follows.
class SessionGate extends StatelessWidget {
  const SessionGate({super.key, required this.session});

  final AccountSession session;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => session.signedIn
          ? Scaffold(
              appBar: AppBar(title: const Text('Orders')),
              body: Center(
                child: FilledButton(
                  onPressed: session.signOut,
                  child: const Text('Sign out'),
                ),
              ),
            )
          : Scaffold(
              appBar: AppBar(title: const Text('Sign in')),
              body: Center(
                child: FilledButton(
                  onPressed: session.signIn,
                  child: const Text('Sign in'),
                ),
              ),
            ),
    );
  }
}
// #enddocregion session

// Exercise 17.5 ---------------------------------------------------------

// #docregion cached-orders
/// Orders, with when they were saved and whether they come from the
/// device instead of the server.
class CachedOrders {
  const CachedOrders(this.orders, {this.cachedAt, required this.fromCache});

  final List<Map<String, Object?>> orders;
  final DateTime? cachedAt;
  final bool fromCache;
}
// #enddocregion cached-orders

// #docregion offline-first
/// Orders that work offline: reads fall back to the cache, and status
/// changes made offline wait in a queue on the device.
class OfflineOrders {
  OfflineOrders(this._remote, this._db, [SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final OrdersApi _remote;
  final OrdersDatabase _db;
  final SharedPreferencesAsync _prefs;
  static const _queueKey = 'pending_status_changes';

  Future<CachedOrders> load() async {
    await sendPending(); // the server first learns what happened offline
    try {
      final orders = await _remote.getOrders();
      await _db.replaceAll(orders);
      return CachedOrders(
        orders,
        cachedAt: await _db.cachedAt(),
        fromCache: false,
      );
    } on ApiException catch (e) {
      if (!isOffline(e)) rethrow;
      final cached = await _db.all();
      if (cached.isEmpty) rethrow;
      return CachedOrders(
        cached,
        cachedAt: await _db.cachedAt(),
        fromCache: true,
      );
    }
  }

  /// Returns true when the change was queued instead of sent.
  Future<bool> updateStatus(int id, String status) async {
    try {
      await _remote.updateStatus(id, status);
      await _db.updateStatus(id, status);
      return false;
    } on ApiException catch (e) {
      if (!isOffline(e)) rethrow;
      await _db.updateStatus(id, status); // show it on the device at once
      final queue = await pending();
      // Only the latest change of each order matters.
      queue[id] = status;
      await _save(queue);
      return true;
    }
  }

  /// The queued changes, by order ID, in the order they were made.
  Future<Map<int, String>> pending() async {
    final json = await _prefs.getString(_queueKey);
    if (json == null) return {};
    return {
      for (final MapEntry(:key, :value)
          in (jsonDecode(json) as Map<String, Object?>).entries)
        int.parse(key): value! as String,
    };
  }

  /// Sends the queued changes, oldest first, and stops at the first one
  /// that fails because the device is still offline.
  Future<void> sendPending() async {
    final queue = await pending();
    for (final MapEntry(key: id, value: status) in queue.entries.toList()) {
      try {
        await _remote.updateStatus(id, status);
      } on ApiException catch (e) {
        if (isOffline(e)) break; // try again later
        // Refused (for example, someone else changed the order): drop
        // it; the next load shows the server's version.
      }
      queue.remove(id);
      await _save(queue);
    }
  }

  Future<void> _save(Map<int, String> queue) => queue.isEmpty
      ? _prefs.remove(_queueKey)
      : _prefs.setString(
          _queueKey,
          jsonEncode({for (final e in queue.entries) '${e.key}': e.value}),
        );

  static bool isOffline(ApiException e) => switch (e) {
    NetworkException() || ApiTimeoutException() => true,
    HttpStatusException(:final statusCode) => statusCode >= 500,
    BadResponseException() => false,
  };
}
// #enddocregion offline-first

// #docregion offline-screen
class OfflineOrdersScreen extends StatefulWidget {
  const OfflineOrdersScreen({super.key, required this.orders});

  final OfflineOrders orders;

  @override
  State<OfflineOrdersScreen> createState() => _OfflineOrdersScreenState();
}

class _OfflineOrdersScreenState extends State<OfflineOrdersScreen> {
  CachedOrders? _data;
  int _waiting = 0;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final data = await widget.orders.load();
      final waiting = (await widget.orders.pending()).length;
      if (!mounted) return;
      setState(() {
        _data = data;
        _waiting = waiting;
        _failed = false;
      });
    } on ApiException {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _ship(int id) async {
    final messenger = ScaffoldMessenger.of(context);
    final queued = await widget.orders.updateStatus(id, 'shipped');
    if (queued) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Saved. It will be sent when online.')),
      );
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (_failed && data == null) {
      return const Center(child: Text('Could not load the orders'));
    }
    if (data == null) return const Center(child: CircularProgressIndicator());
    final cachedAt = data.cachedAt;
    return Column(
      children: [
        if (data.fromCache && cachedAt != null)
          MaterialBanner(
            leading: const Icon(Icons.cloud_off),
            content: Text(
              'Offline, showing orders from '
              '${_time(context, cachedAt)}'
              '${_waiting > 0 ? '. Changes waiting: $_waiting' : ''}',
            ),
            actions: [TextButton(onPressed: _load, child: const Text('Retry'))],
          ),
        Expanded(
          child: ListView(
            children: [
              for (final order in data.orders)
                ListTile(
                  title: Text('#${order['id']} · ${order['customer']}'),
                  subtitle: Text('${order['status']}'),
                  trailing: order['status'] == 'open'
                      ? TextButton(
                          onPressed: () => _ship(order['id']! as int),
                          child: const Text('Ship'),
                        )
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// HH:MM, or 2:30 PM, as the user's locale and settings prefer.
  static String _time(BuildContext context, DateTime time) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(time),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
}
// #enddocregion offline-screen
