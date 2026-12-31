import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import '../ch13/explicit_animations.dart' show CartBadge;
import 'cart_model.dart';

// #docregion scope
/// Makes a [CartModel] available to the subtree, and rebuilds the widgets
/// that depend on it whenever the cart notifies its listeners.
class CartScope extends InheritedNotifier<CartModel> {
  const CartScope({super.key, required CartModel cart, required super.child})
    : super(notifier: cart);

  /// The cart, for use in build methods: the caller rebuilds when the cart
  /// changes.
  static CartModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'No CartScope found above $context.');
    return scope!.notifier!;
  }

  /// The cart, for use in callbacks: no dependency, no rebuilds.
  static CartModel read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'No CartScope found above $context.');
    return scope!.notifier!;
  }
}
// #enddocregion scope

// #docregion consumers
/// Rebuilds when the cart changes, because it calls [CartScope.of].
class CartButton extends StatelessWidget {
  const CartButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final count = CartScope.of(context).count;
    return IconButton(
      tooltip: 'Cart ($count)',
      onPressed: onPressed,
      icon: CartBadge(count: count),
    );
  }
}

/// Never rebuilds because of the cart: it only reads it when tapped.
class AddToCartButton extends StatelessWidget {
  const AddToCartButton({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Add ${product.name} to cart',
      icon: const Icon(Icons.add_shopping_cart),
      onPressed: () => CartScope.read(context).add(product),
    );
  }
}
// #enddocregion consumers

// #docregion owner
class CartScopeDemo extends StatefulWidget {
  const CartScopeDemo({super.key});

  @override
  State<CartScopeDemo> createState() => _CartScopeDemoState();
}

class _CartScopeDemoState extends State<CartScopeDemo> {
  final _cart = CartModel();

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  void _showCart() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('In your cart: ${itemCount(_cart.count)}'),
        action: SnackBarAction(label: 'Clear', onPressed: _cart.clear),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CartScope(
      cart: _cart,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('InheritedNotifier'),
          actions: [CartButton(onPressed: _showCart)],
        ),
        body: ListView(
          children: [
            for (final p in sampleProducts)
              ListTile(
                title: Text(p.name),
                subtitle: Text(p.formattedPrice),
                trailing: AddToCartButton(product: p),
              ),
          ],
        ),
      ),
    );
  }
}
// #enddocregion owner
