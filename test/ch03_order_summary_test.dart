import 'package:fcr_code/ch03/order_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pen = CartLine(sku: 'P', name: 'Pen', unitPrice: 10, quantity: 2);

  test('small order pays shipping and tax', () {
    final s = summarize([pen], taxRate: 0.1);
    expect(s.subtotal, 20);
    expect(s.shipping, 5);
    expect(s.tax, closeTo(2.5, 1e-9)); // 10% of (20 + 5)
    expect(s.total, closeTo(27.5, 1e-9));
    expect(s.itemCount, 2);
  });

  test('orders of 100 or more ship free and coupons apply', () {
    const big = CartLine(sku: 'B', name: 'Bag', unitPrice: 50, quantity: 2);
    final s = summarize([big], taxRate: 0, couponPercent: 10);
    expect(s.shipping, 0);
    expect(s.discount, 10);
    expect(s.total, 90);
  });

  test('invalid input is rejected', () {
    expect(() => summarize([]), throwsArgumentError);
    expect(() => summarize([pen], couponPercent: 60), throwsRangeError);
    const bad = CartLine(sku: 'X', name: 'X', unitPrice: 1, quantity: 0);
    expect(() => summarize([bad]), throwsArgumentError);
  });
}
