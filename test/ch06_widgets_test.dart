import 'package:fcr_code/ch06/counter_page.dart';
import 'package:fcr_code/ch06/inherited_config.dart';
import 'package:fcr_code/ch06/keys_demo.dart';
import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/ch06/product_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('CounterPage increments by step and resets', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterPage(step: 5)));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    expect(find.text('5'), findsOneWidget);
    await tester.tap(find.byTooltip('Reset'));
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('PriceLabel follows AppConfig', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InheritedConfigDemo()));
    expect(find.text('€3.00 excl. tax'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('€3.60 incl. tax'), findsOneWidget);
  });

  testWidgets('with keys, checked state stays with its task', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: KeysDemo()));
    // Check "Call the bank" (the second task).
    await tester.tap(find.text('Call the bank'));
    await tester.pump();
    // Remove the first task.
    await tester.tap(find.byTooltip('Remove first task'));
    await tester.pump();
    final tile = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Call the bank'),
    );
    expect(tile.value, isTrue);
  });

  testWidgets('without keys, checked state moves to the wrong task', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: KeysDemo()));
    await tester.tap(find.byType(Switch)); // turn keys off
    await tester.pump();
    await tester.tap(find.text('Call the bank'));
    await tester.pump();
    await tester.tap(find.byTooltip('Remove first task'));
    await tester.pump();
    final bank = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Call the bank'),
    );
    final flights = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Book flights'),
    );
    expect(bank.value, isFalse); // the bug the keys prevent
    expect(flights.value, isTrue);
  });

  Widget host(Product p, VoidCallback onAdd) => MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 300,
        child: ProductCard(product: p, onAddToCart: onAdd),
      ),
    ),
  );

  testWidgets('in-stock products can be added to the cart', (tester) async {
    var added = 0;
    await tester.pumpWidget(host(sampleProducts[0], () => added++));
    await tester.tap(find.byTooltip('Add to cart'));
    expect(added, 1);
  });

  testWidgets('sold-out products show a chip instead of a button', (
    tester,
  ) async {
    final soldOut = sampleProducts.firstWhere((p) => !p.inStock);
    await tester.pumpWidget(host(soldOut, () {}));
    expect(find.text('Sold out'), findsOneWidget);
    expect(find.byTooltip('Add to cart'), findsNothing);
  });
}
