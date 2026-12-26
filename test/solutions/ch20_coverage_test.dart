// Appendix E, Exercise 20.5: tests for three lines that coverage showed
// were never run.
import 'dart:io';

import 'package:fcr_code/ch15/data/order_repository.dart';
import 'package:fcr_code/ch15/data/orders_api.dart';
import 'package:fcr_code/ch15/data/result.dart';
import 'package:fcr_code/ch15/domain/order.dart';
import 'package:fcr_code/ch15/mvvm/orders_view_model.dart';
import 'package:fcr_code/ch16/api_exception.dart';
import 'package:fcr_code/ch17/cached_orders_api.dart';
import 'package:fcr_code/ch17/orders_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A service that fails every call with [error].
class FailingApi implements OrdersApi {
  FailingApi(this.error);

  final Exception error;

  @override
  Future<List<Map<String, Object?>>> getOrders() async => throw error;

  @override
  Future<void> updateStatus(int id, String status) async => throw error;
}

const order = Order(
  id: 1,
  customer: 'Ada',
  totalCents: 999,
  status: OrderStatus.open,
);

void main() {
  // #docregion coverage-tests
  test('1. a refused update becomes an Err, which the UI rolls back', () async {
    final repository = ApiOrderRepository(
      FailingApi(const HttpStatusException(409)),
    );
    final result = await repository.updateStatus(order, OrderStatus.shipped);
    expect(result, isA<Err<Order>>());
  });

  test(
    '2. a malformed answer is an error, not a reason to use the cache',
    () async {
      sqfliteFfiInit();
      final dir = await Directory.systemTemp.createTemp('coverage');
      addTearDown(() => dir.delete(recursive: true));
      await databaseFactoryFfi.setDatabasesPath(dir.path);
      final db = await OrdersDatabase.open(factory: databaseFactoryFfi);
      addTearDown(db.close);
      await db.replaceAll([
        {'id': 1, 'customer': 'Ada', 'total': 999, 'status': 'open'},
      ]);

      final api = CachedOrdersApi(
        FailingApi(const BadResponseException('not a list')),
        db,
      );
      await expectLater(api.getOrders(), throwsA(isA<BadResponseException>()));
    },
  );

  test('3. a failed load ends in the error state, not in loading', () async {
    final api = FailingApi(const NetworkException('offline'));
    final viewModel = OrdersViewModel(ApiOrderRepository(api));
    await viewModel.load();
    expect(viewModel.hasError, isTrue);
    expect(viewModel.loading, isFalse);
  });
  // #enddocregion coverage-tests
}
