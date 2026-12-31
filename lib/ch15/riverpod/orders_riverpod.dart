import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/order_repository.dart';
import '../data/orders_api.dart';
import '../data/result.dart';
import '../domain/order.dart';
import '../shared/order_widgets.dart';

// #docregion providers
/// Services and repositories: plain providers. Tests override them.
final ordersApiProvider = Provider<OrdersApi>((ref) => FakeOrdersApi());

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => ApiOrderRepository(ref.watch(ordersApiProvider)),
);

/// The screen's state: the orders, loaded asynchronously.
final ordersProvider = AsyncNotifierProvider<OrdersNotifier, List<Order>>(
  OrdersNotifier.new,
);
// #enddocregion providers

// #docregion notifier
class OrdersNotifier extends AsyncNotifier<List<Order>> {
  /// Runs when the provider is first read, and again when it is
  /// invalidated or a provider it watches changes.
  @override
  Future<List<Order>> build() async {
    final result = await ref.watch(orderRepositoryProvider).fetchOrders();
    return switch (result) {
      Ok(:final value) => value,
      Err(:final error) => throw error, // becomes AsyncError
    };
  }

  /// Optimistic update with rollback, as in the view model.
  Future<bool> ship(Order order) async {
    final before = state.value;
    if (before == null) return false;
    state = AsyncData([
      for (final o in before)
        o.id == order.id ? o.copyWith(status: OrderStatus.shipped) : o,
    ]);

    final result = await ref
        .read(orderRepositoryProvider)
        .updateStatus(order, OrderStatus.shipped);
    if (!ref.mounted) return result is Ok; // the provider was disposed
    if (result is Err) {
      state = AsyncData(before);
      return false;
    }
    return true;
  }
}
// #enddocregion notifier

// #docregion view
class RiverpodOrdersView extends ConsumerWidget {
  const RiverpodOrdersView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Orders (Riverpod)')),
      body: orders.when(
        data: (list) => OrderList(
          orders: list,
          onShip: (order) async {
            final notifier = ref.read(ordersProvider.notifier);
            final shipped = await notifier.ship(order);
            if (!shipped && context.mounted) showShipFailed(context);
          },
        ),
        error: (error, _) =>
            ErrorRetry(onRetry: () => ref.invalidate(ordersProvider)),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
// #enddocregion view

// #docregion scope
/// Riverpod's providers live in a ProviderScope, usually at the root of
/// the app: runApp(const ProviderScope(child: MyApp())).
class RiverpodOrdersScreen extends StatelessWidget {
  const RiverpodOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(child: RiverpodOrdersView());
  }
}
// #enddocregion scope
