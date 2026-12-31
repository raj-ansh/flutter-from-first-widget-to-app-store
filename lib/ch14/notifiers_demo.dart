import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import '../ch09/orders.dart' show money;
import 'cart_model.dart';

// #docregion value-notifier
/// Filters the catalog as the user types. Only the list rebuilds on each
/// keystroke; the page and the text field do not.
class ProductSearch extends StatefulWidget {
  const ProductSearch({super.key, required this.onAdd});

  final ValueChanged<Product> onAdd;

  @override
  State<ProductSearch> createState() => _ProductSearchState();
}

class _ProductSearchState extends State<ProductSearch> {
  final _query = ValueNotifier('');

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Search products',
              prefixIcon: Icon(Icons.search),
            ),
            // Setting value notifies listeners, if the value is different.
            onChanged: (text) => _query.value = text.trim().toLowerCase(),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: _query,
            builder: (context, query, _) {
              final matches = [
                for (final p in sampleProducts)
                  if (p.name.toLowerCase().contains(query)) p,
              ];
              if (matches.isEmpty) {
                return const Center(child: Text('No products found'));
              }
              return ListView(
                children: [
                  for (final p in matches)
                    ListTile(
                      title: Text(p.name),
                      subtitle: Text(p.formattedPrice),
                      trailing: IconButton(
                        tooltip: 'Add ${p.name} to cart',
                        icon: const Icon(Icons.add_shopping_cart),
                        onPressed: () => widget.onAdd(p),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
// #enddocregion value-notifier

// #docregion listenable-builder
/// Shows the cart's size and total, and rebuilds when the cart changes.
class CartSummaryBar extends StatelessWidget {
  const CartSummaryBar({super.key, required this.cart, required this.child});

  final CartModel cart;

  /// Built once and reused on every rebuild.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, child) => Material(
        color: Theme.of(context).colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  cart.isEmpty
                      ? 'Your cart is empty'
                      : '${itemCount(cart.count)}, '
                            '${money(cart.totalCents)}',
                ),
              ),
              child!,
            ],
          ),
        ),
      ),
      child: child,
    );
  }
}
// #enddocregion listenable-builder

// #docregion merge
/// Enabled only when the cart has items and the terms are accepted:
/// it listens to two notifiers at once.
class CheckoutButton extends StatelessWidget {
  const CheckoutButton({
    super.key,
    required this.cart,
    required this.acceptedTerms,
    required this.onCheckout,
  });

  final CartModel cart;
  final ValueNotifier<bool> acceptedTerms;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([cart, acceptedTerms]),
      builder: (context, _) => FilledButton(
        onPressed: !cart.isEmpty && acceptedTerms.value ? onCheckout : null,
        child: const Text('Check out'),
      ),
    );
  }
}
// #enddocregion merge

// #docregion owner
/// Owns the notifiers, disposes them, and passes them down.
class NotifiersDemo extends StatefulWidget {
  const NotifiersDemo({super.key});

  @override
  State<NotifiersDemo> createState() => _NotifiersDemoState();
}

class _NotifiersDemoState extends State<NotifiersDemo> {
  final _cart = CartModel();
  final _acceptedTerms = ValueNotifier(false);

  @override
  void dispose() {
    _cart.dispose();
    _acceptedTerms.dispose();
    super.dispose();
  }

  void _checkout() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ordered ${itemCount(_cart.count)}')),
    );
    _cart.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifiers')),
      body: ProductSearch(onAdd: _cart.add),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _acceptedTerms,
              builder: (context, accepted, _) => CheckboxListTile(
                title: const Text('I accept the terms of sale'),
                value: accepted,
                onChanged: (value) => _acceptedTerms.value = value ?? false,
              ),
            ),
            CartSummaryBar(
              cart: _cart,
              child: CheckoutButton(
                cart: _cart,
                acceptedTerms: _acceptedTerms,
                onCheckout: _checkout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// #enddocregion owner
