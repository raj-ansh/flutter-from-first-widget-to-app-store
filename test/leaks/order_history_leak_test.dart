import 'package:fcr_code/ch20/checkout_page.dart';
import 'package:fcr_code/ch21/order_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // After the last test, flutter test fails the file if any tracked
  // object (a controller, notifier or picture) was not disposed.
  testWidgets('the order history disposes what it creates', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OrderHistoryDemo()));
    await tester.enterText(find.byType(TextField), 'Mei');
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the checkout page disposes its controller', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CheckoutDemo()));
    await tester.pumpWidget(const SizedBox());
  });
}
