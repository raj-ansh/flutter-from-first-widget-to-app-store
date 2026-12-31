import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../ch06/product.dart';
import '../ch09/orders.dart' show money;
import '../ch13/implicit_animations.dart' show FavoriteButton;
import '../ch14/cart_model.dart';
import '../ch14/lifting_state.dart' show QuantityStepper;

// Exercise 14.1 ---------------------------------------------------------

/// Chapter 14's `CartLines`, with a remove button on every line.
class RemovableCartLines extends StatelessWidget {
  const RemovableCartLines({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();
    if (cart.isEmpty) {
      return const Center(child: Text('Your cart is empty'));
    }
    return ListView(
      children: [
        for (final line in cart.lines)
          ListTile(
            key: ValueKey(line.product.id),
            title: Text(line.product.name),
            subtitle: Text(money(line.totalCents)),
            // #docregion remove
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                QuantityStepper(
                  value: line.quantity,
                  onChanged: (n) => cart.setQuantity(line.product, n),
                ),
                IconButton(
                  tooltip: 'Remove ${line.product.name}',
                  icon: const Icon(Icons.delete_outline),
                  // Quantity zero removes the line, whatever it was.
                  onPressed: () => cart.setQuantity(line.product, 0),
                ),
              ],
            ),
            // #enddocregion remove
          ),
      ],
    );
  }
}

// Exercise 14.3 ---------------------------------------------------------

// #docregion favorites
/// The IDs of the products the user marked as favorites.
class FavoritesModel extends ChangeNotifier {
  final _ids = <String>{};

  Set<String> get ids => Set.unmodifiable(_ids);

  bool isFavorite(String productId) => _ids.contains(productId);

  void toggle(String productId) {
    if (!_ids.remove(productId)) _ids.add(productId);
    notifyListeners();
  }
}
// #enddocregion favorites

// #docregion favorite-tile
/// A catalog line that rebuilds only when *its* favorite state changes.
class FavoriteCatalogTile extends StatelessWidget {
  const FavoriteCatalogTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    // select compares the bool before and after each change: toggling
    // another product gives the same value, so no rebuild.
    final favorite = context.select(
      (FavoritesModel favorites) => favorites.isFavorite(product.id),
    );
    return ListTile(
      title: Text(product.name),
      subtitle: Text(product.formattedPrice),
      trailing: FavoriteButton(
        favorite: favorite,
        onChanged: (_) => context.read<FavoritesModel>().toggle(product.id),
      ),
    );
  }
}
// #enddocregion favorite-tile

// Exercise 14.5 ---------------------------------------------------------

// #docregion summary
/// The amounts shown at checkout, computed from the cart and the code.
class CheckoutSummary extends ChangeNotifier {
  static const discountPercent = 10;
  static const validCode = 'SAVE10';

  int _subtotalCents = 0;
  int _discountCents = 0;
  bool _codeAccepted = false;

  int get subtotalCents => _subtotalCents;
  int get discountCents => _discountCents;
  int get totalCents => _subtotalCents - _discountCents;
  bool get codeAccepted => _codeAccepted;

  /// Called by the proxy provider whenever the cart or the code changes.
  void update(CartModel cart, String? code) {
    final accepted = code?.trim().toUpperCase() == validCode;
    final subtotal = cart.totalCents;
    // Whole cents, rounded to the nearest one.
    final discount = accepted ? (subtotal * discountPercent / 100).round() : 0;
    if (subtotal == _subtotalCents &&
        discount == _discountCents &&
        accepted == _codeAccepted) {
      return; // nothing changed: no rebuilds
    }
    _subtotalCents = subtotal;
    _discountCents = discount;
    _codeAccepted = accepted;
    notifyListeners();
  }
}
// #enddocregion summary

// #docregion providers
/// Provides the cart, the code and the summary to [child].
class DiscountProviders extends StatelessWidget {
  const DiscountProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartModel()),
        ChangeNotifierProvider(create: (_) => ValueNotifier<String?>(null)),
        // Re-runs update whenever the cart or the code notifies, and keeps
        // the same CheckoutSummary object.
        ChangeNotifierProxyProvider2<
          CartModel,
          ValueNotifier<String?>,
          CheckoutSummary
        >(
          create: (_) => CheckoutSummary(),
          update: (_, cart, code, summary) =>
              summary!..update(cart, code.value),
        ),
      ],
      child: child,
    );
  }
}
// #enddocregion providers

// #docregion summary-view
class CheckoutSummaryView extends StatelessWidget {
  const CheckoutSummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    final summary = context.watch<CheckoutSummary>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            labelText: 'Discount code',
            helperText: summary.codeAccepted ? 'Code applied' : null,
          ),
          onChanged: (text) => context.read<ValueNotifier<String?>>().value =
              text.isEmpty ? null : text,
        ),
        ListTile(
          title: const Text('Subtotal'),
          trailing: Text(money(summary.subtotalCents)),
        ),
        if (summary.discountCents > 0)
          ListTile(
            title: const Text('Discount'),
            trailing: Text('−${money(summary.discountCents)}'),
          ),
        ListTile(
          title: const Text('Total'),
          trailing: Text(money(summary.totalCents)),
        ),
      ],
    );
  }
}
// #enddocregion summary-view
