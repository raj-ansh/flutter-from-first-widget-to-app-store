import 'package:material_ui/material_ui.dart';

import '../ch09/orders.dart';

/// A board with one column per order status. Long-press an order and drag
/// it to another column, or use its menu.
class StatusBoard extends StatefulWidget {
  const StatusBoard({super.key});

  @override
  State<StatusBoard> createState() => _StatusBoardState();
}

class _StatusBoardState extends State<StatusBoard> {
  final _orders = [...sampleOrders];

  void _move(Order order, OrderStatus status) {
    final index = _orders.indexWhere((o) => o.id == order.id);
    setState(() {
      _orders[index] = Order(
        id: order.id,
        customer: order.customer,
        items: order.items,
        totalCents: order.totalCents,
        status: status,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order board')),
      body: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(8),
        children: [
          for (final status in OrderStatus.values)
            SizedBox(
              width: 240,
              child: _StatusColumn(
                status: status,
                orders: [
                  for (final o in _orders)
                    if (o.status == status) o,
                ],
                onMove: _move,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusColumn extends StatelessWidget {
  const _StatusColumn({
    required this.status,
    required this.orders,
    required this.onMove,
  });

  final OrderStatus status;
  final List<Order> orders;
  final void Function(Order order, OrderStatus status) onMove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // #docregion target
    return DragTarget<Order>(
      // Only orders from another column may be dropped here.
      onWillAcceptWithDetails: (details) => details.data.status != status,
      onAcceptWithDetails: (details) => onMove(details.data, status),
      builder: (context, candidates, rejected) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: candidates.isNotEmpty
              ? scheme.primaryContainer
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                '${status.label} (${orders.length})',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final order in orders)
                    _DraggableOrder(order: order, onMove: onMove),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    // #enddocregion target
  }
}

class _DraggableOrder extends StatelessWidget {
  const _DraggableOrder({required this.order, required this.onMove});

  final Order order;
  final void Function(Order order, OrderStatus status) onMove;

  @override
  Widget build(BuildContext context) {
    final card = _OrderCard(order: order, onMove: onMove);
    // #docregion draggable
    return LongPressDraggable<Order>(
      data: order,
      // What follows the finger. It is shown in an overlay, outside this
      // column, so it needs its own size and Material.
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(width: 220, child: _OrderCard(order: order)),
      ),
      // What stays behind in the column while dragging.
      childWhenDragging: Opacity(opacity: 0.4, child: card),
      child: card,
    );
    // #enddocregion draggable
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, this.onMove});

  final Order order;
  final void Function(Order order, OrderStatus status)? onMove;

  @override
  Widget build(BuildContext context) {
    final onMove = this.onMove;
    return Card(
      child: ListTile(
        title: Text('#${order.id}'),
        subtitle: Text(order.customer, overflow: TextOverflow.ellipsis),
        // The same action without dragging, for keyboards, switch access
        // and screen readers.
        trailing: onMove == null
            ? null
            : PopupMenuButton<OrderStatus>(
                tooltip: 'Move order #${order.id}',
                onSelected: (status) => onMove(order, status),
                itemBuilder: (context) => [
                  for (final status in OrderStatus.values)
                    if (status != order.status)
                      PopupMenuItem(
                        value: status,
                        child: Text('Move to ${status.label}'),
                      ),
                ],
              ),
      ),
    );
  }
}
