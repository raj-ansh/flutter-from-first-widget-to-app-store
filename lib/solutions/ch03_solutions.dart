/// Solutions to the starred exercises of Chapter 3 (Appendix E).
library;

import 'dart:math';

import '../ch03/order_summary.dart';

// #docregion initials
/// 'asha verma' -> 'AV'. Extra spaces anywhere are ignored.
String initials(String fullName) => fullName
    .trim()
    .split(RegExp(r'\s+'))
    .where((word) => word.isNotEmpty)
    .map((word) => word[0].toUpperCase())
    .join();
// #enddocregion initials

// #docregion average
/// The average of [values], or null when there are none.
double? averageOrNull(List<int> values) {
  if (values.isEmpty) return null;
  return values.reduce((a, b) => a + b) / values.length;
}

String describeAverage(List<int> values) =>
    'Average: ${averageOrNull(values)?.toStringAsFixed(1) ?? 'no data'}';
// #enddocregion average

// #docregion coupons
/// Like [summarize], with a coupon that is either a percentage or a fixed
/// amount, such as 5 dollars off. The discount never exceeds the
/// subtotal, so the total is never negative.
OrderSummary summarizeWithCoupon(
  List<CartLine> lines, {
  double? couponPercent,
  double? couponAmount,
  double taxRate = 0.18,
  double shippingFee = 5,
}) {
  if (couponPercent != null && couponAmount != null) {
    throw ArgumentError('Use either couponPercent or couponAmount');
  }
  if (couponAmount != null && couponAmount < 0) {
    throw RangeError.value(couponAmount, 'couponAmount');
  }
  // The percentage rules (0 to 50) are checked by summarize itself.
  final base = summarize(
    lines,
    couponPercent: couponPercent,
    taxRate: taxRate,
    shippingFee: shippingFee,
  );
  if (couponAmount == null) return base;

  final discount = min(couponAmount, base.subtotal);
  return OrderSummary(
    subtotal: base.subtotal,
    discount: discount,
    shipping: base.shipping,
    tax: (base.subtotal - discount + base.shipping) * taxRate,
    itemCount: base.itemCount,
  );
}
// #enddocregion coupons
