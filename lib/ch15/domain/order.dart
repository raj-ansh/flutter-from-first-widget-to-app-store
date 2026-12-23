import 'package:equatable/equatable.dart';

// #docregion order
enum OrderStatus {
  open('Open'),
  shipped('Shipped'),
  delivered('Delivered');

  const OrderStatus(this.label);
  final String label;
}

/// An order, as the rest of the app sees it. Immutable, and compared by
/// value thanks to [Equatable].
class Order extends Equatable {
  const Order({
    required this.id,
    required this.customer,
    required this.totalCents,
    required this.status,
  });

  final int id;
  final String customer;
  final int totalCents;
  final OrderStatus status;

  Order copyWith({OrderStatus? status}) => Order(
    id: id,
    customer: customer,
    totalCents: totalCents,
    status: status ?? this.status,
  );

  @override
  List<Object> get props => [id, customer, totalCents, status];
}
// #enddocregion order
