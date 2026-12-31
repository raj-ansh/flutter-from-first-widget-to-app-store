import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fcr_code/ch15/bloc/orders_bloc.dart';
import 'package:fcr_code/ch15/bloc/orders_cubit.dart';
import 'package:fcr_code/ch15/bloc/orders_state.dart';
import 'package:fcr_code/ch15/data/order_repository.dart';
import 'package:fcr_code/ch15/data/orders_api.dart';
import 'package:fcr_code/ch15/data/result.dart';
import 'package:fcr_code/ch15/domain/order.dart';
import 'package:fcr_code/ch15/mvvm/orders_view.dart';
import 'package:fcr_code/ch15/mvvm/orders_view_model.dart';
import 'package:fcr_code/ch15/riverpod/orders_riverpod.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const sample = [
  Order(id: 1, customer: 'Ada', totalCents: 1000, status: OrderStatus.open),
  Order(id: 2, customer: 'Bob', totalCents: 2500, status: OrderStatus.open),
];
final first = sample.first;
final firstShipped = first.copyWith(status: OrderStatus.shipped);

// #docregion fake
/// A repository for tests: answers at once, fails on request, and can
/// hold an answer back until a test releases it.
class FakeOrderRepository implements OrderRepository {
  bool failFetch = false;
  bool failUpdate = false;
  int fetchCalls = 0;
  Completer<void>? fetchGate;
  Completer<void>? updateGate;

  @override
  Future<Result<List<Order>>> fetchOrders() async {
    fetchCalls++;
    await fetchGate?.future;
    return failFetch ? Err(Exception('offline')) : const Ok(sample);
  }

  @override
  Future<Result<Order>> updateStatus(Order order, OrderStatus status) async {
    await updateGate?.future;
    return failUpdate
        ? Err(Exception('refused'))
        : Ok(order.copyWith(status: status));
  }
}
// #enddocregion fake

class BrokenApi implements OrdersApi {
  BrokenApi(this.json);
  final List<Map<String, Object?>> json;

  @override
  Future<List<Map<String, Object?>>> getOrders() async => json;

  @override
  Future<void> updateStatus(int id, String status) async {}
}

/// Forgets to check isClosed: a common mistake.
class CarelessCubit extends Cubit<int> {
  CarelessCubit() : super(0);

  Future<void> load() async {
    await Future<void>.delayed(Duration.zero);
    emit(1);
  }
}

void main() {
  late FakeOrderRepository repository;
  setUp(() => repository = FakeOrderRepository());

  group('repository', () {
    // #docregion repo-test
    test('converts the server format into orders', () async {
      final repo = ApiOrderRepository(FakeOrdersApi(delay: Duration.zero));
      final result = await repo.fetchOrders();
      expect(result, isA<Ok<List<Order>>>());
      final orders = (result as Ok<List<Order>>).value;
      expect(orders, hasLength(4));
      expect(
        orders.first,
        const Order(
          id: 1042,
          customer: 'Ada Byron',
          totalCents: 4999,
          status: OrderStatus.open,
        ),
      );
    });
    // #enddocregion repo-test

    test('turns network and format errors into Err values', () async {
      final offline = FakeOrdersApi(delay: Duration.zero)..offline = true;
      final down = await ApiOrderRepository(offline).fetchOrders();
      expect((down as Err).error, isA<TimeoutException>());

      for (final json in [
        {'id': '1042'},
        {'id': 1, 'customer': 'A', 'total': 1, 'status': 'lost'},
      ]) {
        final result = await ApiOrderRepository(BrokenApi([json]))
            .fetchOrders();
        expect((result as Err).error, isA<FormatException>());
      }
    });

    test('updates the status on the server', () async {
      final api = FakeOrdersApi(delay: Duration.zero);
      final repo = ApiOrderRepository(api);
      final order = ((await repo.fetchOrders()) as Ok<List<Order>>).value[0];
      final updated = await repo.updateStatus(order, OrderStatus.shipped);
      expect((updated as Ok<Order>).value.status, OrderStatus.shipped);
      expect((await api.getOrders()).first['status'], 'shipped');
    });
  });

  group('MVVM', () {
    test('loads the orders, showing progress meanwhile', () async {
      final viewModel = OrdersViewModel(repository);
      addTearDown(viewModel.dispose);
      final loading = viewModel.load();
      expect(viewModel.loading, isTrue);
      await loading;
      expect(viewModel.loading, isFalse);
      expect(viewModel.orders, sample);
    });

    // #docregion vm-test
    test('a refused shipment is rolled back', () async {
      final viewModel = OrdersViewModel(repository);
      addTearDown(viewModel.dispose);
      await viewModel.load();
      repository
        ..failUpdate = true
        ..updateGate = Completer();

      final shipping = viewModel.ship(first);
      expect(viewModel.orders.first, firstShipped); // optimistic

      repository.updateGate!.complete(); // the server answers: refused
      expect(await shipping, isFalse);
      expect(viewModel.orders.first, first); // rolled back
    });
    // #enddocregion vm-test

    testWidgets('the screen ships an order, or explains why not', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: MvvmOrdersScreen(repository: repository)),
      );
      await tester.pump();
      expect(find.text('Ship'), findsNWidgets(2));

      await tester.tap(find.text('Ship').first);
      await tester.pump();
      expect(find.text('Ship'), findsOneWidget);

      repository.failUpdate = true;
      await tester.tap(find.text('Ship'));
      await tester.pump();
      expect(find.text('Could not ship the order. Try again.'), findsOneWidget);
      expect(find.text('Ship'), findsOneWidget); // rolled back
    });

    testWidgets('closing the screen while loading is safe', (tester) async {
      repository.fetchGate = Completer();
      await tester.pumpWidget(
        MaterialApp(home: MvvmOrdersScreen(repository: repository)),
      );
      await tester.pumpWidget(const SizedBox()); // disposes the view model
      repository.fetchGate!.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('Riverpod', () {
    // #docregion riverpod-test
    test('the notifier loads and ships through the repository', () async {
      final container = ProviderContainer.test(
        overrides: [orderRepositoryProvider.overrideWithValue(repository)],
      );

      final orders = await container.read(ordersProvider.future);
      expect(orders, sample);

      final notifier = container.read(ordersProvider.notifier);
      expect(await notifier.ship(orders.first), isTrue);
      expect(container.read(ordersProvider).value!.first, firstShipped);
    });
    // #enddocregion riverpod-test

    // #docregion auto-retry-test
    testWidgets('a failed provider is retried automatically', (tester) async {
      repository.failFetch = true;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [orderRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: RiverpodOrdersView()),
        ),
      );
      await tester.pump(); // the build fails...
      await tester.pump();
      // ...but a retry is scheduled, so the provider is still loading.
      expect(repository.fetchCalls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Could not load the orders'), findsNothing);

      repository.failFetch = false; // the network comes back
      await tester.pump(const Duration(milliseconds: 200)); // first retry
      await tester.pump();
      expect(repository.fetchCalls, 2);
      expect(find.text('Ship'), findsNWidgets(2));
    });
    // #enddocregion auto-retry-test

    // #docregion retry-test
    testWidgets('with retries off, Retry reloads the orders', (tester) async {
      repository.failFetch = true;
      await tester.pumpWidget(
        ProviderScope(
          retry: (retryCount, error) => null, // no automatic retries
          overrides: [orderRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: RiverpodOrdersView()),
        ),
      );
      await tester.pump(const Duration(seconds: 10));
      expect(repository.fetchCalls, 1);

      repository.failFetch = false;
      await tester.tap(find.text('Retry')); // ref.invalidate(ordersProvider)
      await tester.pump();
      await tester.pump();
      expect(repository.fetchCalls, 2);
      expect(find.text('Ship'), findsNWidgets(2));
    });
    // #enddocregion retry-test
  });

  group('Cubit', () {
    blocTest<OrdersCubit, OrdersState>(
      'loads the orders',
      build: () => OrdersCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [const OrdersLoading(), const OrdersLoaded(sample)],
    );

    blocTest<OrdersCubit, OrdersState>(
      'reports a failure',
      build: () => OrdersCubit(repository..failFetch = true),
      act: (cubit) => cubit.load(),
      expect: () => [const OrdersLoading(), const OrdersFailure()],
    );

    // #docregion cubit-test
    blocTest<OrdersCubit, OrdersState>(
      'a refused shipment is rolled back and reported',
      build: () => OrdersCubit(repository..failUpdate = true),
      seed: () => const OrdersLoaded(sample),
      act: (cubit) => cubit.ship(first),
      expect: () => [
        OrdersLoaded([firstShipped, sample[1]]),
        const OrdersLoaded(sample, shipFailed: true),
      ],
    );
    // #enddocregion cubit-test

    test('emitting after close throws, unless isClosed is checked', () async {
      final careless = CarelessCubit();
      final loading = careless.load();
      await careless.close();
      await expectLater(
        loading,
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            'Cannot emit new states after calling close',
          ),
        ),
      );

      repository.fetchGate = Completer();
      final cubit = OrdersCubit(repository);
      final load = cubit.load();
      await cubit.close();
      repository.fetchGate!.complete();
      await load; // completes quietly
    });

    testWidgets('the view shows a snack bar when shipping fails', (
      tester,
    ) async {
      repository.failUpdate = true;
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => OrdersCubit(repository)..load(),
            child: const CubitOrdersView(),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Ship').first);
      await tester.pump();
      expect(find.text('Could not ship the order. Try again.'), findsOneWidget);
    });
  });

  group('Bloc', () {
    blocTest<OrdersBloc, OrdersState>(
      'loads the orders when requested',
      build: () => OrdersBloc(repository),
      act: (bloc) => bloc.add(const OrdersRequested()),
      expect: () => [const OrdersLoading(), const OrdersLoaded(sample)],
    );

    blocTest<OrdersBloc, OrdersState>(
      'ships an order',
      build: () => OrdersBloc(repository),
      seed: () => const OrdersLoaded(sample),
      act: (bloc) => bloc.add(OrderShipped(first)),
      expect: () => [
        OrdersLoaded([firstShipped, sample[1]]),
      ],
    );

    test('close() lets the running handler finish first', () async {
      repository.fetchGate = Completer();
      final bloc = OrdersBloc(repository)..add(const OrdersRequested());
      await Future<void>.delayed(Duration.zero); // the handler starts
      final closing = bloc.close();
      repository.fetchGate!.complete(); // the answer arrives after close()
      await closing; // no error: the handler finished before closing
      expect(bloc.state, const OrdersLoaded(sample));
      expect(bloc.isClosed, isTrue);
    });

    test('an event without a handler is an error', () {
      final bloc = _HalfBloc();
      addTearDown(bloc.close);
      expect(
        () => bloc.add(
          const OrderShipped(
            Order(
              id: 9,
              customer: 'X',
              totalCents: 1,
              status: OrderStatus.open,
            ),
          ),
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains(
              'add(OrderShipped) was called without a registered '
              'event handler.',
            ),
          ),
        ),
      );
    });
  });
}

/// Registers a handler for one event type only.
class _HalfBloc extends Bloc<OrdersEvent, OrdersState> {
  _HalfBloc() : super(const OrdersLoading()) {
    on<OrdersRequested>((event, emit) {});
  }
}
