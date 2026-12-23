/// Order data shared by the list, table and tab examples in Chapter 9.
library;

enum OrderStatus {
  open('Open'),
  shipped('Shipped'),
  delivered('Delivered');

  const OrderStatus(this.label);
  final String label;
}

class Order {
  const Order({
    required this.id,
    required this.customer,
    required this.items,
    required this.totalCents,
    required this.status,
  });

  final int id;
  final String customer;
  final int items;
  final int totalCents;
  final OrderStatus status;

  String get initials =>
      customer.split(' ').map((part) => part[0]).take(2).join();
}

String money(int cents) =>
    '\$${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';

const sampleOrders = [
  Order(
    id: 1042,
    customer: 'Asha Verma',
    items: 3,
    totalCents: 12900,
    status: OrderStatus.open,
  ),
  Order(
    id: 1043,
    customer: 'Daniel Okafor',
    items: 1,
    totalCents: 4999,
    status: OrderStatus.shipped,
  ),
  Order(
    id: 1044,
    customer: 'Mei Lin',
    items: 5,
    totalCents: 31550,
    status: OrderStatus.delivered,
  ),
  Order(
    id: 1045,
    customer: 'Lucas Silva',
    items: 2,
    totalCents: 8900,
    status: OrderStatus.open,
  ),
  Order(
    id: 1046,
    customer: 'Priya Nair',
    items: 4,
    totalCents: 15675,
    status: OrderStatus.shipped,
  ),
  Order(
    id: 1047,
    customer: 'Tom Becker',
    items: 1,
    totalCents: 2450,
    status: OrderStatus.delivered,
  ),
];
