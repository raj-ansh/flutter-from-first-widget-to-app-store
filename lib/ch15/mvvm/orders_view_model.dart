import 'package:flutter/foundation.dart';

import '../data/order_repository.dart';
import '../data/result.dart';
import '../domain/order.dart';

// #docregion view-model
/// The state of the orders screen, and the actions the user can take.
/// It depends on the repository interface, never on widgets.
class OrdersViewModel extends ChangeNotifier {
  OrdersViewModel(this._repository);

  final OrderRepository _repository;

  List<Order> _orders = const [];
  bool _loading = false;
  Exception? _error;
  bool _disposed = false;

  List<Order> get orders => _orders;
  bool get loading => _loading;
  bool get hasError => _error != null;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.fetchOrders();
    if (_disposed) return; // the screen closed while we waited
    switch (result) {
      case Ok(:final value):
        _orders = value;
      case Err(:final error):
        _error = error;
    }
    _loading = false;
    notifyListeners();
  }

  /// Marks an order as shipped at once (an optimistic update), and puts
  /// it back if the server refuses. Returns whether it succeeded.
  Future<bool> ship(Order order) async {
    final before = _orders;
    _orders = _replace(order.copyWith(status: OrderStatus.shipped));
    notifyListeners();

    final result = await _repository.updateStatus(order, OrderStatus.shipped);
    if (_disposed) return result is Ok;
    if (result is Err) {
      _orders = before; // roll back
      notifyListeners();
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  List<Order> _replace(Order updated) => [
    for (final o in _orders) o.id == updated.id ? updated : o,
  ];
}
// #enddocregion view-model
