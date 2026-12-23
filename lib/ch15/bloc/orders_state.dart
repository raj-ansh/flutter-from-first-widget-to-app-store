import 'package:equatable/equatable.dart';

import '../domain/order.dart';

// #docregion state
/// Every state the orders screen can be in. Sealed: a switch over an
/// OrdersState must handle all three.
sealed class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

final class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

final class OrdersFailure extends OrdersState {
  const OrdersFailure();
}

final class OrdersLoaded extends OrdersState {
  const OrdersLoaded(this.orders, {this.shipFailed = false});

  final List<Order> orders;

  /// True for one state after a shipment was refused, so that the screen
  /// can show a message.
  final bool shipFailed;

  @override
  List<Object?> get props => [orders, shipFailed];
}
// #enddocregion state
