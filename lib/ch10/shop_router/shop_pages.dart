import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../ch06/product.dart';
import '../../ch09/orders.dart';
import 'auth.dart';

// #docregion shell
/// The frame around the three tabs. [StatefulNavigationShell] shows the
/// current branch and remembers the navigation stack of every branch.
class ShopShellScaffold extends StatelessWidget {
  const ShopShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // Tapping the current tab again returns to its first page.
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Shop'),
          NavigationDestination(
            icon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          NavigationDestination(icon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}
// #enddocregion shell

// #docregion catalog
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key, this.category});

  /// From the query string: /catalog?category=Audio
  final String? category;

  @override
  Widget build(BuildContext context) {
    final products = [
      for (final p in sampleProducts)
        if (category == null || p.category == category) p,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(category ?? 'All products')),
      body: ListView(
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final c in ['Audio', 'Computers', 'Lifestyle'])
                ActionChip(
                  label: Text(c),
                  onPressed: () => context.go('/catalog?category=$c'),
                ),
            ],
          ),
          for (final product in products)
            ListTile(
              title: Text(product.name),
              subtitle: Text(product.formattedPrice),
              onTap: () => context.go('/catalog/product/${product.id}'),
            ),
        ],
      ),
    );
  }
}
// #enddocregion catalog

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final product = sampleProducts.where((p) => p.id == id).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(product?.name ?? 'Unknown product')),
      body: Center(
        child: Text(
          product == null
              ? 'There is no product with ID "$id".'
              : '${product.name}: ${product.formattedPrice}',
        ),
      ),
    );
  }
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: ListView(
        children: [
          for (final order in sampleOrders)
            ListTile(
              title: Text('Order #${order.id}'),
              subtitle: Text(order.customer),
              onTap: () => context.go('/orders/${order.id}'),
            ),
        ],
      ),
    );
  }
}

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Order #$id')),
      body: Center(child: Text('Details of order #$id')),
    );
  }
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.auth});

  final AuthState auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: Center(
        // Signing out is enough: the router's redirect does the rest.
        child: FilledButton(
          onPressed: auth.signOut,
          child: const Text('Sign out'),
        ),
      ),
    );
  }
}

// #docregion login
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthState auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Center(
        // No navigation here: signIn() notifies the router, whose redirect
        // sends the user on to the page they originally asked for.
        child: FilledButton(
          onPressed: auth.signIn,
          child: const Text('Sign in'),
        ),
      ),
    );
  }
}
// #enddocregion login

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text('Nothing lives at $location.'),
            FilledButton(
              onPressed: () => context.go('/catalog'),
              child: const Text('Go to the shop'),
            ),
          ],
        ),
      ),
    );
  }
}
