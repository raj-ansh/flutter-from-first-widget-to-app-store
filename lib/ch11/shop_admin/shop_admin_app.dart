import 'package:material_ui/material_ui.dart';

import '../../ch09/orders.dart';
import '../adaptive_scaffold.dart';
import '../app_theme.dart';
import '../status_colors.dart';
import 'appearance_page.dart';
import 'orders_pane.dart';

/// The Chapter 9 shop admin, themed and adaptive.
///
/// Run on its own with: flutter run -t lib/ch11/shop_admin/shop_admin_app.dart
void main() => runApp(const ShopAdminApp());

// #docregion app
class ShopAdminApp extends StatefulWidget {
  const ShopAdminApp({super.key, this.initialMode = ThemeMode.system});

  final ThemeMode initialMode;

  @override
  State<ShopAdminApp> createState() => _ShopAdminAppState();
}

class _ShopAdminAppState extends State<ShopAdminApp> {
  late final _settings = ThemeSettings(widget.initialMode);

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      // Built once and passed in: changing the theme mode rebuilds only
      // MaterialApp, which animates to the new theme.
      child: AdminShell(settings: _settings),
      builder: (context, shell) => MaterialApp(
        title: 'Shop admin',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _settings.value,
        home: shell,
      ),
    );
  }
}
// #enddocregion app

class AdminShell extends StatefulWidget {
  const AdminShell({super.key, required this.settings});

  final ThemeSettings settings;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  static const _destinations = [
    ShellDestination(
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      label: 'Dashboard',
    ),
    ShellDestination(
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      label: 'Orders',
    ),
    ShellDestination(
      icon: Icons.palette_outlined,
      selectedIcon: Icons.palette,
      label: 'Appearance',
    ),
  ];

  int _tab = 0;
  final _orders = [...sampleOrders];
  int? _selectedId;

  void _newOrder() {
    final order = Order(
      id: _orders.last.id + 1,
      customer: 'Walk-in customer',
      items: 1,
      totalCents: 1999,
      status: OrderStatus.open,
    );
    setState(() {
      _orders.add(order);
      _selectedId = order.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    // #docregion shell
    return AdaptiveScaffold(
      title: const Text('Shop admin'),
      destinations: _destinations,
      selectedIndex: _tab,
      onDestinationSelected: (index) => setState(() => _tab = index),
      action: _tab == 1
          ? ShellAction(
              icon: Icons.add,
              label: 'New order',
              onPressed: _newOrder,
            )
          : null,
      body: IndexedStack(
        index: _tab,
        children: [
          DashboardPane(orders: _orders),
          OrdersPane(
            orders: _orders,
            selectedId: _selectedId,
            onSelected: (id) => setState(() => _selectedId = id),
          ),
          AppearancePage(settings: widget.settings),
        ],
      ),
    );
    // #enddocregion shell
  }
}

/// The number of orders in each status.
class DashboardPane extends StatelessWidget {
  const DashboardPane({super.key, required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final status in OrderStatus.values)
          Card(
            child: ListTile(
              title: Text(
                '${orders.where((o) => o.status == status).length} orders',
              ),
              trailing: StatusChip(status: status),
            ),
          ),
      ],
    );
  }
}
