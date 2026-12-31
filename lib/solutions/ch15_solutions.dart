import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ch09/orders.dart' show money;
import '../ch15/data/order_repository.dart';
import '../ch15/data/orders_api.dart';
import '../ch15/data/result.dart';
import '../ch15/domain/order.dart';
import '../ch15/riverpod/orders_riverpod.dart' show ordersProvider;
import '../ch15/shared/order_widgets.dart' show ErrorRetry;

// Exercise 15.1 ---------------------------------------------------------

/// Chapter 15's view model, with a second action. Shipping and
/// delivering differ only in the new status, so both use one method.
class DeliveryViewModel extends ChangeNotifier {
  DeliveryViewModel(this._repository);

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
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        _orders = value;
      case Err(:final error):
        _error = error;
    }
    _loading = false;
    notifyListeners();
  }

  // #docregion deliver
  Future<bool> ship(Order order) => _setStatus(order, OrderStatus.shipped);

  Future<bool> deliver(Order order) => _setStatus(order, OrderStatus.delivered);

  /// An optimistic update: show the new status at once, and put the old
  /// list back if the server refuses.
  Future<bool> _setStatus(Order order, OrderStatus status) async {
    final before = _orders;
    _orders = [
      for (final o in _orders)
        o.id == order.id ? o.copyWith(status: status) : o,
    ];
    notifyListeners();

    final result = await _repository.updateStatus(order, status);
    if (_disposed) return result is Ok;
    if (result is Err) {
      _orders = before; // roll back
      notifyListeners();
      return false;
    }
    return true;
  }
  // #enddocregion deliver

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

// #docregion deliver-list
/// The shared `OrderList`, with one action button for each status that
/// has a next step.
class DeliveryOrderList extends StatelessWidget {
  const DeliveryOrderList({
    super.key,
    required this.orders,
    required this.onShip,
    required this.onDeliver,
  });

  final List<Order> orders;
  final ValueChanged<Order> onShip;
  final ValueChanged<Order> onDeliver;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (final order in orders)
          ListTile(
            key: ValueKey(order.id),
            title: Text('#${order.id} · ${order.customer}'),
            subtitle: Text(
              '${money(order.totalCents)} · ${order.status.label}',
            ),
            trailing: switch (order.status) {
              OrderStatus.open => TextButton(
                onPressed: () => onShip(order),
                child: const Text('Ship'),
              ),
              OrderStatus.shipped => TextButton(
                onPressed: () => onDeliver(order),
                child: const Text('Deliver'),
              ),
              OrderStatus.delivered => null,
            },
          ),
      ],
    );
  }
}
// #enddocregion deliver-list

// Exercise 15.3 ---------------------------------------------------------

// #docregion filter
/// The status the user picked, or null for all orders.
class StatusFilter extends Notifier<OrderStatus?> {
  @override
  OrderStatus? build() => null;

  void select(OrderStatus? status) => state = status;
}

final statusFilterProvider = NotifierProvider<StatusFilter, OrderStatus?>(
  StatusFilter.new,
);

/// The orders to show: derived from the loaded orders and the filter.
/// It filters what ordersProvider already holds; it never loads.
final filteredOrdersProvider = Provider<AsyncValue<List<Order>>>((ref) {
  final filter = ref.watch(statusFilterProvider);
  return ref
      .watch(ordersProvider)
      .whenData(
        (orders) => filter == null
            ? orders
            : [
                for (final o in orders)
                  if (o.status == filter) o,
              ],
      );
});
// #enddocregion filter

// #docregion filter-view
class FilteredOrdersView extends ConsumerWidget {
  const FilteredOrdersView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(statusFilterProvider);
    final orders = ref.watch(filteredOrdersProvider);
    return Column(
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final status in [null, ...OrderStatus.values])
              ChoiceChip(
                label: Text(status?.label ?? 'All'),
                selected: filter == status,
                onSelected: (_) =>
                    ref.read(statusFilterProvider.notifier).select(status),
              ),
          ],
        ),
        Expanded(
          child: orders.when(
            data: (list) => ListView(
              children: [
                for (final o in list)
                  ListTile(title: Text('#${o.id} · ${o.status.label}')),
              ],
            ),
            error: (_, _) =>
                ErrorRetry(onRetry: () => ref.invalidate(ordersProvider)),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ),
      ],
    );
  }
}
// #enddocregion filter-view

// Exercise 15.5 ---------------------------------------------------------

// #docregion offline-repository
/// Orders, and whether they may be out of date.
typedef OrdersSnapshot = ({List<Order> orders, bool stale});

/// Remembers the last list loaded. When the service fails, it answers
/// with that list, marked as stale, instead of an error.
class CachingOrderRepository {
  CachingOrderRepository(OrdersApi api) : _api = ApiOrderRepository(api);

  final ApiOrderRepository _api;
  List<Order>? _last;

  Future<Result<OrdersSnapshot>> fetchOrders() async {
    switch (await _api.fetchOrders()) {
      case Ok(:final value):
        _last = value;
        return Ok((orders: value, stale: false));
      case Err(:final error):
        final last = _last;
        // With nothing saved yet, the error is all we can return.
        if (last == null) return Err(error);
        return Ok((orders: last, stale: true));
    }
  }

  Future<Result<Order>> updateStatus(Order order, OrderStatus status) async {
    final result = await _api.updateStatus(order, status);
    if (result case Ok(value: final updated)) {
      // Keep the saved list in step with the server.
      _last = [
        for (final o in _last ?? const <Order>[])
          o.id == updated.id ? updated : o,
      ];
    }
    return result;
  }
}
// #enddocregion offline-repository

class OfflineOrdersViewModel extends ChangeNotifier {
  OfflineOrdersViewModel(this._repository);

  final CachingOrderRepository _repository;

  List<Order> orders = const [];
  bool stale = false;
  bool loading = false;
  bool failed = false;
  bool _disposed = false;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    final result = await _repository.fetchOrders();
    if (_disposed) return;
    switch (result) {
      case Ok(value: (:final orders, :final stale)):
        this.orders = orders;
        this.stale = stale;
        failed = false;
      case Err():
        failed = true;
    }
    loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

// #docregion offline-view
class OfflineOrdersView extends StatelessWidget {
  const OfflineOrdersView({super.key, required this.viewModel});

  final OfflineOrdersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.failed) return ErrorRetry(onRetry: viewModel.load);
        if (viewModel.loading && viewModel.orders.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            if (viewModel.stale)
              MaterialBanner(
                leading: const Icon(Icons.cloud_off),
                content: const Text(
                  'You are offline. These orders may be out of date.',
                ),
                actions: [
                  TextButton(
                    onPressed: viewModel.loading ? null : viewModel.load,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            Expanded(
              child: ListView(
                children: [
                  for (final o in viewModel.orders)
                    ListTile(title: Text('#${o.id} · ${o.status.label}')),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
// #enddocregion offline-view
