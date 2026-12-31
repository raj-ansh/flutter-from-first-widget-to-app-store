import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/ch14/cart_model.dart';
import 'package:fcr_code/solutions/ch14_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

final earbuds = sampleProducts[0]; // $49.99
final keyboard = sampleProducts[1]; // $89.00

/// Counts the builds of every tile, by product ID.
final builds = <String, int>{};

class CountingTile extends FavoriteCatalogTile {
  const CountingTile({super.key, required super.product});

  @override
  Widget build(BuildContext context) {
    builds.update(product.id, (n) => n + 1, ifAbsent: () => 1);
    return super.build(context);
  }
}

void main() {
  // #docregion remove-test
  testWidgets('Remove deletes the whole line', (tester) async {
    final cart = CartModel()
      ..setQuantity(earbuds, 3)
      ..add(keyboard);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: cart,
        child: const MaterialApp(home: Scaffold(body: RemovableCartLines())),
      ),
    );
    await tester.tap(find.byTooltip('Remove Wireless Earbuds'));
    await tester.pump();

    expect(cart.quantityOf(earbuds.id), 0);
    expect(find.text('Wireless Earbuds'), findsNothing);
    expect(find.text('Mechanical Keyboard'), findsOneWidget);
  });
  // #enddocregion remove-test

  group('Exercise 14.3', () {
    // #docregion favorites-test
    test('toggle adds and removes, and notifies each time', () {
      final favorites = FavoritesModel();
      var notified = 0;
      favorites.addListener(() => notified++);

      favorites.toggle('p1');
      expect(favorites.isFavorite('p1'), isTrue);
      favorites.toggle('p1');
      expect(favorites.isFavorite('p1'), isFalse);
      expect(notified, 2);
      expect(() => favorites.ids.add('p2'), throwsUnsupportedError);
    });

    testWidgets('toggling one favorite rebuilds only its tile', (tester) async {
      builds.clear();
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => FavoritesModel(),
          child: MaterialApp(
            home: Scaffold(
              body: ListView(
                children: [
                  for (final p in sampleProducts.take(3))
                    CountingTile(product: p),
                ],
              ),
            ),
          ),
        ),
      );
      expect(builds, {'p1': 1, 'p2': 1, 'p3': 1});

      await tester.tap(find.byTooltip('Add to favorites').first);
      await tester.pumpAndSettle();

      expect(builds, {'p1': 2, 'p2': 1, 'p3': 1});
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    });
    // #enddocregion favorites-test
  });

  group('Exercise 14.5', () {
    test('the discount is 10 percent, rounded to whole cents', () {
      final cart = CartModel()..add(earbuds);
      final summary = CheckoutSummary()..update(cart, null);
      expect(summary.totalCents, 4999);

      summary.update(cart, ' save10 '); // spaces and case do not matter
      expect(summary.discountCents, 500); // 499.9 cents, rounded
      expect(summary.totalCents, 4499);

      summary.update(cart, 'SAVE20');
      expect(summary.discountCents, 0);
    });

    test('an update that changes nothing does not notify', () {
      final cart = CartModel()..add(earbuds);
      final summary = CheckoutSummary()..update(cart, 'SAVE10');
      var notified = 0;
      summary.addListener(() => notified++);
      summary.update(cart, 'save10');
      expect(notified, 0);
    });

    // #docregion summary-test
    testWidgets('the summary follows the cart and the code', (tester) async {
      await tester.pumpWidget(
        const DiscountProviders(
          child: MaterialApp(home: Scaffold(body: CheckoutSummaryView())),
        ),
      );
      final context = tester.element(find.byType(CheckoutSummaryView));
      final cart = context.read<CartModel>();
      String total() => tester
          .widget<Text>(
            find
                .descendant(
                  of: find.widgetWithText(ListTile, 'Total'),
                  matching: find.byType(Text),
                )
                .last,
          )
          .data!;

      cart.add(keyboard);
      await tester.pump();
      expect(total(), r'$89.00');

      await tester.enterText(find.byType(TextField), 'SAVE10');
      await tester.pump();
      expect(find.text('Code applied'), findsOneWidget);
      expect(find.text(r'−$8.90'), findsOneWidget);
      expect(total(), r'$80.10');

      cart.add(earbuds); // the cart changes; the code stays
      await tester.pump();
      expect(total(), r'$125.09'); // 138.99 minus 13.90

      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      expect(total(), r'$138.99');
    });
    // #enddocregion summary-test
  });
}
