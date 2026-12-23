import '../ch15/data/orders_api.dart';
import '../ch16/api_exception.dart';
import 'orders_database.dart';

// #docregion cached
/// Chapter 15's OrdersApi with an offline cache. It wraps another
/// OrdersApi (a decorator), so nothing above it changes.
class CachedOrdersApi implements OrdersApi {
  CachedOrdersApi(this._remote, this._db);

  final OrdersApi _remote;
  final OrdersDatabase _db;

  /// Fresh data when the server answers; the last saved list when the
  /// device is offline. Other errors, and an empty cache, still fail.
  @override
  Future<List<Map<String, Object?>>> getOrders() async {
    try {
      final orders = await _remote.getOrders();
      await _db.replaceAll(orders);
      return orders;
    } on ApiException catch (e) {
      if (!_isOffline(e)) rethrow;
      final cached = await _db.all();
      if (cached.isEmpty) rethrow;
      return cached;
    }
  }

  /// Changes go to the server first; the cache follows only on success.
  @override
  Future<void> updateStatus(int id, String status) async {
    await _remote.updateStatus(id, status);
    await _db.updateStatus(id, status);
  }

  static bool _isOffline(ApiException e) => switch (e) {
    NetworkException() || ApiTimeoutException() => true,
    HttpStatusException(:final statusCode) => statusCode >= 500,
    BadResponseException() => false,
  };
}
// #enddocregion cached
