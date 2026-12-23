import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/order_repository.dart';
import '../data/result.dart';
import '../domain/order.dart';
import 'orders_state.dart';

// #docregion events
/// Everything that can happen to the orders screen, as objects.
sealed class OrdersEvent {
  const OrdersEvent();
}

final class OrdersRequested extends OrdersEvent {
  const OrdersRequested();
}

final class OrderShipped extends OrdersEvent {
  const OrderShipped(this.order);
  final Order order;
}
// #enddocregion events

// #docregion bloc
/// A Bloc: events in, states out. Each event type has a handler.
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(this._repository) : super(const OrdersLoading()) {
    on<OrdersRequested>(_onRequested);
    on<OrderShipped>(_onShip);
  }

  final OrderRepository _repository;

  Future<void> _onRequested(
    OrdersRequested event,
    Emitter<OrdersState> emit,
  ) async {
    emit(const OrdersLoading());
    final result = await _repository.fetchOrders();
    emit(switch (result) {
      Ok(:final value) => OrdersLoaded(value),
      Err() => const OrdersFailure(),
    });
  }

  Future<void> _onShip(OrderShipped event, Emitter<OrdersState> emit) async {
    const shipped = OrderStatus.shipped;
    if (state case OrdersLoaded(:final orders)) {
      final order = event.order;
      emit(
        OrdersLoaded([
          for (final o in orders)
            o.id == order.id ? o.copyWith(status: shipped) : o,
        ]),
      );
      final result = await _repository.updateStatus(order, shipped);
      if (result is Err) emit(OrdersLoaded(orders, shipFailed: true));
    }
  }
}
// #enddocregion bloc
