/// Presentational widgets shared by the MVVM, Riverpod and Bloc versions
/// of the orders screen. They receive data and callbacks; they know
/// nothing about where the data comes from.
library;

import 'package:material_ui/material_ui.dart';

import '../../ch09/orders.dart' show money;
import '../domain/order.dart';

// #docregion list
class OrderList extends StatelessWidget {
  const OrderList({super.key, required this.orders, required this.onShip});

  final List<Order> orders;
  final ValueChanged<Order> onShip;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (final order in orders)
          ListTile(
            key: ValueKey(order.id),
            title: Text('#${order.id} · ${order.customer}'),
            subtitle: Text(
              '${money(order.totalCents)} · '
              '${order.status.label}',
            ),
            trailing: order.status == OrderStatus.open
                ? TextButton(
                    onPressed: () => onShip(order),
                    child: const Text('Ship'),
                  )
                : null,
          ),
      ],
    );
  }
}
// #enddocregion list

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Could not load the orders'),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

void showShipFailed(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Could not ship the order. Try again.')),
  );
}
