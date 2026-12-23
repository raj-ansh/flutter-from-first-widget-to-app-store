// Chapter 3 real-world example: print a receipt for a shopping cart.
import 'package:fcr_code/ch03/order_summary.dart';

void main() {
  const cart = [
    CartLine(sku: 'NB-01', name: 'Notebook A5', unitPrice: 4.5, quantity: 3),
    CartLine(sku: 'PN-10', name: 'Gel pen (pack)', unitPrice: 6.25),
    CartLine(sku: 'BG-02', name: 'Laptop sleeve', unitPrice: 29.99),
  ];

  final summary = summarize(cart, couponPercent: 10);
  print(receipt(cart, summary));

  try {
    summarize(cart, couponPercent: 80);
  } on RangeError catch (e) {
    print('\nRejected coupon: $e');
  }
}
