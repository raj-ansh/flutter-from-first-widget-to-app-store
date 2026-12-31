import 'package:material_ui/material_ui.dart';

import 'list_demo.dart';
import 'orders.dart';

/// The anatomy of a [Scaffold]: app bar, body, floating action button,
/// bottom navigation bar and snack bars.
class ShopShell extends StatefulWidget {
  const ShopShell({super.key});

  @override
  State<ShopShell> createState() => _ShopShellState();
}

class _ShopShellState extends State<ShopShell> {
  int _tab = 0;
  final _orders = [...sampleOrders];

  // #docregion snackbar
  void _createOrder() {
    final order = Order(
      id: _orders.last.id + 1,
      customer: 'Walk-in customer',
      items: 1,
      totalCents: 1999,
      status: OrderStatus.open,
    );
    setState(() => _orders.add(order));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar() // replace, rather than queue, older messages
      ..showSnackBar(
        SnackBar(
          content: Text('Order #${order.id} created'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => setState(() => _orders.remove(order)),
          ),
        ),
      );
  }
  // #enddocregion snackbar

  @override
  Widget build(BuildContext context) {
    // #docregion scaffold
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop admin'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      // IndexedStack keeps every page alive, so each keeps its scroll
      // position when the user switches tabs.
      body: IndexedStack(
        index: _tab,
        children: [
          const Center(child: Text('Dashboard')),
          OrdersList(orders: _orders),
          const Center(child: Text('Profile')),
        ],
      ),
      floatingActionButton: _tab == 1
          ? FloatingActionButton.extended(
              onPressed: _createOrder,
              icon: const Icon(Icons.add),
              label: const Text('New order'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: _orders.length,
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: const Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
    // #enddocregion scaffold
  }
}
