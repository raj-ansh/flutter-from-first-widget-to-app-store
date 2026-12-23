import '../domain/order.dart';
import 'orders_api.dart';
import 'result.dart';

// #docregion interface
/// The single source of truth for orders. The UI layer depends on this
/// interface only, so tests can replace the implementation.
abstract interface class OrderRepository {
  Future<Result<List<Order>>> fetchOrders();
  Future<Result<Order>> updateStatus(Order order, OrderStatus status);
}
// #enddocregion interface

// #docregion impl
class ApiOrderRepository implements OrderRepository {
  ApiOrderRepository(this._api);

  final OrdersApi _api;

  @override
  Future<Result<List<Order>>> fetchOrders() async {
    try {
      final json = await _api.getOrders();
      return Ok([for (final item in json) _orderFromJson(item)]);
    } on Exception catch (e) {
      return Err(e); // network and format errors become values
    }
  }

  @override
  Future<Result<Order>> updateStatus(Order order, OrderStatus status) async {
    try {
      await _api.updateStatus(order.id, status.name);
      return Ok(order.copyWith(status: status));
    } on Exception catch (e) {
      return Err(e);
    }
  }

  /// Converts the server's format into the app's model, and rejects
  /// anything unexpected (Chapter 4: patterns).
  static Order _orderFromJson(Map<String, Object?> json) => switch (json) {
    {
      'id': final int id,
      'customer': final String customer,
      'total': final int total,
      'status': final String status,
    } =>
      Order(
        id: id,
        customer: customer,
        totalCents: total,
        status:
            OrderStatus.values.asNameMap()[status] ??
            (throw FormatException('Unknown status: $status')),
      ),
    _ => throw FormatException('Not an order: $json'),
  };
}
// #enddocregion impl
