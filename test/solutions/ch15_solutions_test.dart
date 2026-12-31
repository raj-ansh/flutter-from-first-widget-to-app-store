import 'dart:async';

import 'package:fcr_code/ch15/data/order_repository.dart';
import 'package:fcr_code/ch15/data/orders_api.dart';
import 'package:fcr_code/ch15/data/result.dart';
import 'package:fcr_code/ch15/domain/order.dart';
import 'package:fcr_code/ch15/riverpod/orders_riverpod.dart';
import 'package:fcr_code/solutions/ch15_solutions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const shipped = Order(
  id: 1,
  customer: 'Ada Byron',
  totalCents: 4999,
  status: OrderStatus.shipped,
);
const open = Order(
  id: 2,
  customer: 'Grace Lee',
  totalCents: 12950,
  status: OrderStatus.open,
);

class FakeRepository implements OrderRepository {
  bool refuse = false;
  int fetchCalls = 0;
  Completer<void>? updateGate;

  @override
  Future<Result<List<Order>>> fetchOrders() async {
    fetchCalls++;
    return const Ok([shipped, open]);
  }

  @override
  Future<Result<Order>> updateStatus(Order order, OrderStatus status) async {
    await updateGate?.future;
    return refuse
        ? Err(Exception('refused'))
        : Ok(order.copyWith(status: status));
  }
}

void main() {
  group('Exercise 15.1', () {
    // #docregion deliver-test
    test('a refused delivery rolls back', () async {
      final repository = FakeRepository()..refuse = true;
      final viewModel = DeliveryViewModel(repository);
      await viewModel.load();

      repository.updateGate = Completer();
      final delivering = viewModel.deliver(shipped);
      // At once, before the server answers: the optimistic update.
      expect(viewModel.orders.first.status, OrderStatus.delivered);

      repository.updateGate!.complete();
      expect(await delivering, isFalse);
      expect(viewModel.orders.first.status, OrderStatus.shipped);
    });
    // #enddocregion deliver-test

    test('an accepted delivery stays', () async {
      final viewModel = DeliveryViewModel(FakeRepository());
      await viewModel.load();
      expect(await viewModel.deliver(shipped), isTrue);
      expect(viewModel.orders.first.status, OrderStatus.delivered);
    });

    testWidgets('each status shows its next action', (tester) async {
      Order? delivered;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DeliveryOrderList(
              orders: const [shipped, open],
              onShip: (_) {},
              onDeliver: (order) => delivered = order,
            ),
          ),
        ),
      );
      expect(find.text('Ship'), findsOneWidget);
      await tester.tap(find.text('Deliver'));
      expect(delivered, shipped);
    });
  });

  group('Exercise 15.3', () {
    // #docregion filter-test
    test('changing the filter does not reload the orders', () async {
      final repository = FakeRepository();
      final container = ProviderContainer.test(
        overrides: [orderRepositoryProvider.overrideWithValue(repository)],
      );
      // Keep the derived provider alive, as a widget would.
      container.listen(filteredOrdersProvider, (_, _) {});
      await container.read(ordersProvider.future);
      expect(container.read(filteredOrdersProvider).value, [shipped, open]);

      final filter = container.read(statusFilterProvider.notifier);
      filter.select(OrderStatus.open);
      expect(container.read(filteredOrdersProvider).value, [open]);
      filter.select(null);
      expect(container.read(filteredOrdersProvider).value, hasLength(2));

      expect(repository.fetchCalls, 1); // loaded once only
    });
    // #enddocregion filter-test

    testWidgets('the chips filter the list', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            orderRepositoryProvider.overrideWithValue(FakeRepository()),
          ],
          child: const MaterialApp(home: Scaffold(body: FilteredOrdersView())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNWidgets(2));
      await tester.tap(find.text('Shipped'));
      await tester.pumpAndSettle();
      expect(find.text('#1 · Shipped'), findsOneWidget);
      expect(find.text('#2 · Open'), findsNothing);
    });
  });

  group('Exercise 15.5', () {
    // #docregion offline-test
    test('offline, the last list comes back marked as stale', () async {
      final api = FakeOrdersApi(delay: Duration.zero);
      final repository = CachingOrderRepository(api);

      api.offline = true;
      expect(await repository.fetchOrders(), isA<Err<OrdersSnapshot>>());

      api.offline = false;
      final fresh = await repository.fetchOrders() as Ok<OrdersSnapshot>;
      expect(fresh.value.stale, isFalse);

      api.offline = true;
      final saved = await repository.fetchOrders() as Ok<OrdersSnapshot>;
      expect(saved.value.stale, isTrue);
      expect(saved.value.orders, fresh.value.orders);
    });

    test('a status change also updates the saved list', () async {
      final api = FakeOrdersApi(delay: Duration.zero);
      final repository = CachingOrderRepository(api);
      final first =
          (await repository.fetchOrders() as Ok<OrdersSnapshot>).value.orders;
      await repository.updateStatus(first.first, OrderStatus.shipped);

      api.offline = true;
      final saved = await repository.fetchOrders() as Ok<OrdersSnapshot>;
      expect(saved.value.orders.first.status, OrderStatus.shipped);
    });

    testWidgets('the banner shows while the data is stale', (tester) async {
      final api = FakeOrdersApi(delay: Duration.zero);
      final viewModel = OfflineOrdersViewModel(CachingOrderRepository(api));
      addTearDown(viewModel.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: OfflineOrdersView(viewModel: viewModel)),
        ),
      );
      unawaited(viewModel.load());
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNWidgets(4));
      expect(find.byType(MaterialBanner), findsNothing);

      api.offline = true;
      unawaited(viewModel.load());
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNWidgets(4)); // still shown
      expect(find.byType(MaterialBanner), findsOneWidget);

      api.offline = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.byType(MaterialBanner), findsNothing);
    });
    // #enddocregion offline-test
  });
}
