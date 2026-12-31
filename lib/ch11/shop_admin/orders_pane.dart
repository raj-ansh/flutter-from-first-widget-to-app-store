import 'package:material_ui/material_ui.dart';

import '../../ch09/orders.dart';
import '../status_colors.dart';

/// One row of the order list.
class OrderRow extends StatelessWidget {
  const OrderRow({
    super.key,
    required this.order,
    required this.selected,
    required this.onTap,
  });

  final Order order;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: selected,
      leading: CircleAvatar(child: Text(order.initials)),
      title: Text(order.customer),
      subtitle: Text('Order #${order.id} · ${money(order.totalCents)}'),
      trailing: StatusChip(status: order.status),
      onTap: onTap,
    );
  }
}

/// The details of one order.
class OrderDetails extends StatelessWidget {
  const OrderDetails({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Order #${order.id}', style: text.headlineSmall),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StatusChip(status: order.status),
        ),
        const SizedBox(height: 16),
        Text(order.customer, style: text.titleMedium),
        Text('${order.items} items · ${money(order.totalCents)}'),
      ],
    );
  }
}

/// The details on a page of their own, for compact layouts.
class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: OrderDetails(order: order),
    );
  }
}

// #docregion pane
/// The order list, with the selected order's details beside it when there
/// is room for both, or on a page of their own when there is not.
class OrdersPane extends StatelessWidget {
  const OrdersPane({
    super.key,
    required this.orders,
    required this.selectedId,
    required this.onSelected,
  });

  /// The narrowest body that shows the list and the details side by side.
  static const twoPaneWidth = 720.0;

  final List<Order> orders;
  final int? selectedId;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoPanes = constraints.maxWidth >= twoPaneWidth;
        final list = ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return OrderRow(
              order: order,
              selected: twoPanes && order.id == selectedId,
              onTap: () {
                onSelected(order.id);
                if (!twoPanes) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => OrderDetailsPage(order: order),
                    ),
                  );
                }
              },
            );
          },
        );
        if (!twoPanes) return list;

        final selected = orders.where((o) => o.id == selectedId).firstOrNull;
        return Row(
          children: [
            SizedBox(width: 360, child: list),
            const VerticalDivider(width: 1),
            Expanded(
              child: selected == null
                  ? const Center(child: Text('Select an order'))
                  : OrderDetails(order: selected),
            ),
          ],
        );
      },
    );
  }
}
// #enddocregion pane
