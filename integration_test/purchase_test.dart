// Appendix E, Exercise 20.5: the whole purchase, on a device:
//   flutter test integration_test/purchase_test.dart
// #docregion purchase
import 'package:fcr_code/ch04/payment.dart';
import 'package:fcr_code/ch09/catalog_page.dart' show FakeCatalogRepository;
import 'package:fcr_code/ch20/checkout_page.dart' show DebugAnalytics;
import 'package:fcr_code/ch20/checkout_service.dart';
import 'package:fcr_code/solutions/ch20_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('add two products, change a quantity, pay', (tester) async {
    await tester.pumpWidget(
      PurchaseApp(
        catalog: FakeCatalogRepository(), // answers after 600 ms
        service: CheckoutService(FakePaymentGateway(), DebugAnalytics()),
      ),
    );
    await tester.pumpAndSettle();

    // The catalog: add two products.
    await tester.tap(find.byTooltip('Add Wireless Earbuds to cart'));
    await tester.tap(find.byTooltip('Add Mechanical Keyboard to cart'));
    await tester.pump();
    await tester.tap(find.byTooltip('Cart (2)'));
    await tester.pumpAndSettle();

    // The cart: two keyboards instead of one.
    final keyboard = find.ancestor(
      of: find.text('Mechanical Keyboard'),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(of: keyboard, matching: find.byTooltip('Increase')),
    );
    await tester.pump();
    expect(find.text(r'$178.00'), findsOneWidget); // 2 × $89.00

    // The checkout: 49.99 + 178.00 = 227.99.
    await tester.tap(find.text('Check out'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('card')),
      '4242 4242 4242 4242',
    );
    await tester.tap(find.text(r'Pay $227.99'));
    await tester.pumpAndSettle();

    expect(find.text('Payment received'), findsOneWidget);
    expect(find.text('TX-1'), findsOneWidget);
  });
}
// #enddocregion purchase
