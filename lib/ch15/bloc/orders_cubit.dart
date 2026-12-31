import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/order_repository.dart';
import '../data/orders_api.dart';
import '../data/result.dart';
import '../domain/order.dart';
import '../shared/order_widgets.dart';
import 'orders_state.dart';

// #docregion cubit
/// A Cubit: methods in, states out.
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repository) : super(const OrdersLoading());

  final OrderRepository _repository;

  Future<void> load() async {
    emit(const OrdersLoading());
    final result = await _repository.fetchOrders();
    if (isClosed) return; // emitting after close() throws
    emit(switch (result) {
      Ok(:final value) => OrdersLoaded(value),
      Err() => const OrdersFailure(),
    });
  }

  Future<void> ship(Order order) async {
    const shipped = OrderStatus.shipped;
    if (state case OrdersLoaded(:final orders)) {
      emit(
        OrdersLoaded([
          for (final o in orders)
            o.id == order.id ? o.copyWith(status: shipped) : o,
        ]),
      );
      final result = await _repository.updateStatus(order, shipped);
      if (isClosed) return;
      if (result is Err) emit(OrdersLoaded(orders, shipFailed: true));
    }
  }
}
// #enddocregion cubit

// #docregion view
class CubitOrdersView extends StatelessWidget {
  const CubitOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders (Cubit)')),
      // BlocConsumer = BlocListener (one-off reactions such as snack
      // bars) + BlocBuilder (what to display).
      body: BlocConsumer<OrdersCubit, OrdersState>(
        listenWhen: (_, state) => state is OrdersLoaded && state.shipFailed,
        listener: (context, _) => showShipFailed(context),
        builder: (context, state) => switch (state) {
          OrdersLoading() => const Center(child: CircularProgressIndicator()),
          OrdersFailure() => ErrorRetry(
            onRetry: () => context.read<OrdersCubit>().load(),
          ),
          OrdersLoaded(:final orders) => OrderList(
            orders: orders,
            onShip: (order) => context.read<OrdersCubit>().ship(order),
          ),
        },
      ),
    );
  }
}
// #enddocregion view

// #docregion provide
class CubitOrdersScreen extends StatelessWidget {
  const CubitOrdersScreen({super.key, this.repository});

  final OrderRepository? repository;

  @override
  Widget build(BuildContext context) {
    // BlocProvider creates the cubit lazily and closes it when removed.
    return BlocProvider(
      create: (_) =>
          OrdersCubit(repository ?? ApiOrderRepository(FakeOrdersApi()))
            ..load(),
      child: const CubitOrdersView(),
    );
  }
}
// #enddocregion provide
