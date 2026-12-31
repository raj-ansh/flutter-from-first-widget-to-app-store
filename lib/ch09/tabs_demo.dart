import 'package:material_ui/material_ui.dart';

import 'list_demo.dart';
import 'orders.dart';

List<Order> ordersWith(OrderStatus status) =>
    sampleOrders.where((order) => order.status == status).toList();

// #docregion default
/// Tabs with an implicit controller from [DefaultTabController].
class OrderTabs extends StatelessWidget {
  const OrderTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: OrderStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Orders'),
          bottom: TabBar(
            tabs: [
              for (final status in OrderStatus.values) Tab(text: status.label),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final status in OrderStatus.values)
              OrdersList(orders: ordersWith(status)),
          ],
        ),
      ),
    );
  }
}
// #enddocregion default

/// Tabs with an explicit [TabController], to react to tab changes.
class ControlledTabs extends StatefulWidget {
  const ControlledTabs({super.key});

  @override
  State<ControlledTabs> createState() => _ControlledTabsState();
}

// #docregion controller
class _ControlledTabsState extends State<ControlledTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {})); // rebuild when the tab changes

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Messages'),
            Tab(text: 'Archive'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          Center(child: Text('3 new messages')),
          Center(child: Text('No archived messages')),
        ],
      ),
      // Only the first tab offers a compose button.
      floatingActionButton: _tabs.index == 0
          ? FloatingActionButton(
              tooltip: 'Compose',
              onPressed: () {},
              child: const Icon(Icons.edit),
            )
          : null,
    );
  }
}

// #enddocregion controller
