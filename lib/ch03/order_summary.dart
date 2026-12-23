/// Pure Dart logic for the Chapter 3 real-world example: summarizing a
/// shopping cart. It has no Flutter imports, so it runs anywhere.
library;

// #docregion model
/// A single line in a shopping cart.
class CartLine {
  const CartLine({
    required this.sku,
    required this.name,
    required this.unitPrice,
    this.quantity = 1,
  });

  final String sku;
  final String name;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;
}
// #enddocregion model

// #docregion summary
/// The result of summarizing a cart.
class OrderSummary {
  const OrderSummary({
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.tax,
    required this.itemCount,
  });

  final double subtotal;
  final double discount;
  final double shipping;
  final double tax;
  final int itemCount;

  double get total => subtotal - discount + shipping + tax;
}

/// Summarizes [lines].
///
/// Rules:
/// * an optional [couponPercent] (0-50) is applied to the subtotal;
/// * orders with a subtotal of 100 or more get free shipping, otherwise a
///   [shippingFee] is added before tax;
/// * [taxRate] is applied to the discounted amount plus shipping.
OrderSummary summarize(
  List<CartLine> lines, {
  double taxRate = 0.18,
  double? couponPercent,
  double shippingFee = 5,
}) {
  if (lines.isEmpty) {
    throw ArgumentError.value(lines, 'lines', 'Cart must not be empty');
  }
  for (final line in lines) {
    if (line.quantity <= 0) {
      throw ArgumentError('Quantity for ${line.sku} must be positive');
    }
  }
  final percent = couponPercent ?? 0;
  if (percent < 0 || percent > 50) {
    throw RangeError.range(percent, 0, 50, 'couponPercent');
  }

  final subtotal = lines.fold<double>(0, (sum, l) => sum + l.lineTotal);
  final discount = subtotal * percent / 100;
  final double shipping = subtotal >= 100 ? 0 : shippingFee;
  final tax = (subtotal - discount + shipping) * taxRate;
  final itemCount = lines.fold<int>(0, (sum, l) => sum + l.quantity);

  return OrderSummary(
    subtotal: subtotal,
    discount: discount,
    shipping: shipping,
    tax: tax,
    itemCount: itemCount,
  );
}
// #enddocregion summary

// #docregion format
/// Formats an amount with two decimals, for example `$12.50`.
String money(double amount) => '\$${amount.toStringAsFixed(2)}';

/// Builds a printable receipt.
String receipt(List<CartLine> lines, OrderSummary s) {
  final buffer = StringBuffer();
  for (final line in lines) {
    buffer.writeln(
      '${line.quantity} x ${line.name.padRight(18)}'
      '${money(line.lineTotal).padLeft(10)}',
    );
  }
  buffer
    ..writeln('-' * 32)
    ..writeln('Items: ${s.itemCount}')
    ..writeln('Subtotal: ${money(s.subtotal)}')
    ..writeln('Discount: -${money(s.discount)}')
    ..writeln('Shipping: ${money(s.shipping)}')
    ..writeln('Tax: ${money(s.tax)}')
    ..write('TOTAL: ${money(s.total)}');
  return buffer.toString();
}
// #enddocregion format
