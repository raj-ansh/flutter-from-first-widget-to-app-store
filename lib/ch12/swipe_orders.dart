import 'package:material_ui/material_ui.dart';

import '../ch09/list_demo.dart';
import '../ch09/orders.dart';

/// Orders that can be archived (swipe right) or deleted (swipe left).
class SwipeOrdersPage extends StatefulWidget {
  const SwipeOrdersPage({super.key});

  @override
  State<SwipeOrdersPage> createState() => _SwipeOrdersPageState();
}

class _SwipeOrdersPageState extends State<SwipeOrdersPage> {
  final _orders = [...sampleOrders];

  Future<bool> _confirmDelete(Order order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete order #${order.id}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  // #docregion remove
  void _remove(Order order, String verb) {
    final index = _orders.indexOf(order);
    setState(() => _orders.removeAt(index));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Order #${order.id} $verb'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => setState(() => _orders.insert(index, order)),
          ),
        ),
      );
  }
  // #enddocregion remove

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Swipe to archive')),
      body: ListView.builder(
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          // #docregion dismissible
          return Dismissible(
            key: ValueKey(order.id),
            // Shown while swiping from start to end (right, in English).
            background: _SwipeBackground(
              icon: Icons.archive_outlined,
              label: 'Archive',
              color: scheme.secondaryContainer,
              alignment: AlignmentDirectional.centerStart,
            ),
            // Shown while swiping from end to start.
            secondaryBackground: _SwipeBackground(
              icon: Icons.delete_outline,
              label: 'Delete',
              color: scheme.errorContainer,
              alignment: AlignmentDirectional.centerEnd,
            ),
            confirmDismiss: (direction) async =>
                direction == DismissDirection.endToStart
                ? _confirmDelete(order)
                : true,
            onDismissed: (direction) => _remove(
              order,
              direction == DismissDirection.endToStart ? 'deleted' : 'archived',
            ),
            child: OrderTile(order: order),
          );
          // #enddocregion dismissible
        },
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.icon,
    required this.label,
    required this.color,
    required this.alignment,
  });

  final IconData icon;
  final String label;
  final Color color;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [Icon(icon), Text(label)],
      ),
    );
  }
}
