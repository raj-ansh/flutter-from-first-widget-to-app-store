import 'dart:async';

// #docregion api
/// A service: a thin wrapper around one data source, here the shop's
/// server. It speaks the server's language (JSON-like maps) and knows
/// nothing about the app's models. Chapter 16 implements it over HTTP.
abstract interface class OrdersApi {
  Future<List<Map<String, Object?>>> getOrders();
  Future<void> updateStatus(int id, String status);
}
// #enddocregion api

/// An in-memory server with a delay, for the examples and the app.
class FakeOrdersApi implements OrdersApi {
  FakeOrdersApi({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;

  /// Set to make the next calls fail, as an unreachable server would.
  bool offline = false;

  final _orders = <Map<String, Object?>>[
    {'id': 1042, 'customer': 'Ada Byron', 'total': 4999, 'status': 'open'},
    {'id': 1043, 'customer': 'Grace Lee', 'total': 12950, 'status': 'open'},
    {'id': 1044, 'customer': 'Alan Kay', 'total': 3599, 'status': 'shipped'},
    {'id': 1045, 'customer': 'Edsger Wu', 'total': 8900, 'status': 'open'},
  ];

  Future<void> _call() async {
    await Future<void>.delayed(delay);
    if (offline) throw TimeoutException('The server did not answer');
  }

  @override
  Future<List<Map<String, Object?>>> getOrders() async {
    await _call();
    return [for (final order in _orders) Map.of(order)];
  }

  @override
  Future<void> updateStatus(int id, String status) async {
    await _call();
    _orders.firstWhere((order) => order['id'] == id)['status'] = status;
  }
}
