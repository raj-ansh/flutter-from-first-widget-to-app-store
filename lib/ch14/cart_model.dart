/// The shopping cart used by every example in Chapter 14.
library;

import 'package:flutter/foundation.dart';

import '../ch06/product.dart';

// #docregion line
/// One product in the cart, with its quantity. Immutable: the cart
/// replaces a line when its quantity changes.
@immutable
class CartLine {
  const CartLine(this.product, this.quantity);

  final Product product;
  final int quantity;

  int get totalCents => product.priceCents * quantity;
}
// #enddocregion line

/// '1 item', '2 items'. Chapter 19 handles plurals in every language.
String itemCount(int count) => count == 1 ? '1 item' : '$count items';

// #docregion model
/// The cart's state, and the only code that may change it.
class CartModel extends ChangeNotifier {
  // Private, so that nothing outside can change the cart without
  // notifying listeners. Map keeps the order in which products were added.
  final Map<String, CartLine> _lines = {};

  /// A read-only view of the lines.
  List<CartLine> get lines => List.unmodifiable(_lines.values);

  bool get isEmpty => _lines.isEmpty;

  /// The number of items, counting quantities.
  int get count => _lines.values.fold(0, (sum, line) => sum + line.quantity);

  int get totalCents =>
      _lines.values.fold(0, (sum, line) => sum + line.totalCents);

  int quantityOf(String productId) => _lines[productId]?.quantity ?? 0;

  void add(Product product) {
    setQuantity(product, quantityOf(product.id) + 1);
  }

  /// Sets a product's quantity; zero removes it from the cart.
  void setQuantity(Product product, int quantity) {
    if (quantity < 0) {
      throw ArgumentError.value(quantity, 'quantity', 'must not be negative');
    }
    if (quantity == quantityOf(product.id)) return; // nothing changed
    if (quantity == 0) {
      _lines.remove(product.id);
    } else {
      _lines[product.id] = CartLine(product, quantity);
    }
    notifyListeners(); // tell everyone who listens to rebuild
  }

  void clear() {
    if (_lines.isEmpty) return;
    _lines.clear();
    notifyListeners();
  }
}
// #enddocregion model
