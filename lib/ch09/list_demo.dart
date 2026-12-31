import 'package:material_ui/material_ui.dart';

import 'orders.dart';

// #docregion tile
/// One order, shown with the standard Material list row.
class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.order, this.onTap});

  final Order order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text(order.initials)),
      title: Text(order.customer),
      subtitle: Text('Order #${order.id} · ${order.items} items'),
      trailing: Text(money(order.totalCents)),
      onTap: onTap,
    );
  }
}
// #enddocregion tile

/// A short list with separators between the rows.
class OrdersList extends StatelessWidget {
  const OrdersList({super.key, this.orders = sampleOrders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    // #docregion separated
    return ListView.separated(
      itemCount: orders.length,
      itemBuilder: (context, index) => OrderTile(order: orders[index]),
      separatorBuilder: (context, index) => const Divider(height: 1),
    );
    // #enddocregion separated
  }
}

const categories = [
  'All',
  'Audio',
  'Computers',
  'Lifestyle',
  'Home',
  'Outdoor',
  'Toys',
];

/// A horizontal list on top of a list with a thousand rows.
class LongListDemo extends StatelessWidget {
  const LongListDemo({super.key});

  static const itemCount = 1000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Long lists')),
      body: Column(
        children: [
          // #docregion horizontal
          SizedBox(
            height: 56, // a horizontal list needs a bounded height
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) =>
                  ActionChip(label: Text(categories[index]), onPressed: () {}),
            ),
          ),
          // #enddocregion horizontal
          // #docregion builder
          Expanded(
            child: ListView.builder(
              itemCount: itemCount,
              itemExtent: 56, // every row is 56 pixels high
              itemBuilder: (context, index) => ListTile(
                leading: Text('${index + 1}'),
                title: Text('Order #${2000 + index}'),
              ),
            ),
          ),
          // #enddocregion builder
        ],
      ),
    );
  }
}
