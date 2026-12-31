import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/ch09/catalog_page.dart';
import 'package:fcr_code/ch14/cart_model.dart';
import 'package:fcr_code/ch14/cart_scope.dart';
import 'package:fcr_code/ch14/lifting_state.dart';
import 'package:fcr_code/ch14/notifiers_demo.dart';
import 'package:fcr_code/ch14/provider_shop.dart';
import 'package:fcr_code/ch14/shop_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

final earbuds = sampleProducts[0]; // $49.99
final keyboard = sampleProducts[1]; // $89.00

Widget app(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('CartModel', () {
    // #docregion model-test
    test('keeps its totals right and notifies on every change', () {
      final cart = CartModel();
      addTearDown(cart.dispose);
      var notifications = 0;
      cart.addListener(() => notifications++);

      cart
        ..add(earbuds)
        ..add(earbuds)
        ..add(keyboard);
      expect(cart.count, 3);
      expect(cart.totalCents, 2 * 4999 + 8900);
      expect(notifications, 3);

      cart.setQuantity(keyboard, 0); // removes the line
      expect(cart.lines.map((line) => line.product.id), ['p1']);
      expect(notifications, 4);

      cart.setQuantity(earbuds, 2); // same quantity: no notification
      expect(notifications, 4);
    });
    // #enddocregion model-test

    test('its lines cannot be changed from outside', () {
      final cart = CartModel()..add(earbuds);
      addTearDown(cart.dispose);
      expect(
        () => cart.lines.add(CartLine(keyboard, 1)),
        throwsUnsupportedError,
      );
      expect(() => cart.setQuantity(earbuds, -1), throwsArgumentError);
    });

    test('a disposed model reports that it was used', () {
      final cart = CartModel()..dispose();
      expect(
        () => cart.add(earbuds),
        throwsA(
          isA<FlutterError>().having(
            (e) => e.message,
            'message',
            contains('A CartModel was used after being disposed.'),
          ),
        ),
      );
    });

    test('itemCount uses the singular for one', () {
      expect(itemCount(1), '1 item');
      expect(itemCount(0), '0 items');
      expect(itemCount(3), '3 items');
    });
  });

  group('ValueNotifier', () {
    test('notifies only when the new value is different', () {
      final query = ValueNotifier('');
      addTearDown(query.dispose);
      var notifications = 0;
      query.addListener(() => notifications++);

      query.value = 'head';
      query.value = 'head';
      expect(notifications, 1);
    });

    // #docregion list-test
    test('changing a list inside it does not notify', () {
      final tags = ValueNotifier<List<String>>([]);
      addTearDown(tags.dispose);
      var notifications = 0;
      tags.addListener(() => notifications++);

      tags.value.add('sale'); // same list object: nobody is told
      expect(notifications, 0);

      tags.value = [...tags.value, 'new']; // a new list: listeners run
      expect(notifications, 1);
    });
    // #enddocregion list-test
  });

  group('lifting state', () {
    testWidgets('the stepper changes the total in its parent', (tester) async {
      await tester.pumpWidget(app(OrderLineEditor(product: earbuds)));
      expect(find.text(r'$49.99'), findsOneWidget);

      await tester.tap(find.byTooltip('Increase'));
      await tester.pump();
      expect(find.text('2'), findsOneWidget);
      expect(find.text(r'$99.98'), findsOneWidget);

      await tester.tap(find.byTooltip('Decrease'));
      await tester.pump();
      final decrease = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.remove),
      );
      expect(decrease.onPressed, isNull); // min is 1
    });
  });

  group('notifiers', () {
    testWidgets('the search filters the list as the user types', (
      tester,
    ) async {
      await tester.pumpWidget(app(ProductSearch(onAdd: (_) {})));
      expect(find.byType(ListTile), findsNWidgets(sampleProducts.length));

      await tester.enterText(find.byType(TextField), 'Head');
      await tester.pump();
      expect(find.text('Noise-Canceling Headphones'), findsOneWidget);
      expect(find.byType(ListTile), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.text('No products found'), findsOneWidget);
    });

    testWidgets('checkout needs items and accepted terms', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: NotifiersDemo()));
      FilledButton checkout() => tester.widget(find.byType(FilledButton));
      expect(checkout().onPressed, isNull);
      expect(find.text('Your cart is empty'), findsOneWidget);

      await tester.tap(find.byTooltip('Add Wireless Earbuds to cart'));
      await tester.pump();
      expect(find.text(r'1 item, $49.99'), findsOneWidget);
      expect(checkout().onPressed, isNull); // terms not accepted yet

      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(checkout().onPressed, isNotNull);

      await tester.tap(find.text('Check out'));
      await tester.pump();
      expect(find.text('Ordered 1 item'), findsOneWidget);
      expect(find.text('Your cart is empty'), findsOneWidget);
    });
  });

  group('InheritedNotifier', () {
    // #docregion rebuild-test
    testWidgets('only dependents of the cart rebuild', (tester) async {
      final cart = CartModel();
      addTearDown(cart.dispose);
      var dependentBuilds = 0;
      var readerBuilds = 0;

      await tester.pumpWidget(
        app(
          CartScope(
            cart: cart,
            child: Column(
              children: [
                Builder(
                  builder: (context) {
                    dependentBuilds++;
                    return Text('Count: ${CartScope.of(context).count}');
                  },
                ),
                Builder(
                  builder: (context) {
                    readerBuilds++;
                    return TextButton(
                      onPressed: () => CartScope.read(context).add(earbuds),
                      child: const Text('Add'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Add'));
      await tester.pump();

      expect(find.text('Count: 1'), findsOneWidget);
      expect(dependentBuilds, 2); // built, then rebuilt by the change
      expect(readerBuilds, 1); // built once only
    });
    // #enddocregion rebuild-test

    testWidgets('the cart button shows the number of items', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: CartScopeDemo()));
      await tester.tap(find.byTooltip('Add Wireless Earbuds to cart'));
      await tester.tap(find.byTooltip('Add Mechanical Keyboard to cart'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Cart (2)'), findsOneWidget);

      await tester.tap(find.byTooltip('Cart (2)'));
      await tester.pumpAndSettle();
      expect(find.text('In your cart: 2 items'), findsOneWidget);
    });
  });

  group('InheritedModel', () {
    // #docregion aspect-test
    testWidgets('a dependent rebuilds only for its own aspect', (tester) async {
      var compact = false;
      var densityBuilds = 0;
      var currencyBuilds = 0;
      late StateSetter setCompact;

      // Created once, so only a dependency can make these rebuild.
      final dependents = Column(
        children: [
          Builder(
            builder: (context) {
              densityBuilds++;
              return Text('Compact: ${ShopSettings.compactOf(context)}');
            },
          ),
          Builder(
            builder: (context) {
              currencyBuilds++;
              return Text(ShopSettings.currencyOf(context));
            },
          ),
        ],
      );
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) {
              setCompact = setState;
              return ShopSettings(
                currency: 'USD',
                compact: compact,
                child: dependents,
              );
            },
          ),
        ),
      );
      setCompact(() => compact = true);
      await tester.pump();

      expect(find.text('Compact: true'), findsOneWidget);
      expect(densityBuilds, 2);
      expect(currencyBuilds, 1); // the currency did not change
    });
    // #enddocregion aspect-test
  });

  group('provider', () {
    testWidgets('add to cart, change quantities and place an order', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderShopApp(
          createCatalog: () => FakeCatalogRepository(delay: Duration.zero),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add Wireless Earbuds to cart'));
      await tester.tap(find.byTooltip('Add Wireless Earbuds to cart'));
      await tester.tap(find.byTooltip('Add Mechanical Keyboard to cart'));
      await tester.pumpAndSettle();
      expect(find.text(r'$49.99 · 2 in cart'), findsOneWidget);
      expect(find.text('Out of stock'), findsOneWidget);

      await tester.tap(find.byTooltip('Cart (3)'));
      await tester.pumpAndSettle();
      expect(find.text(r'Total $188.98'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('p2')),
          matching: find.byTooltip('Decrease'),
        ),
      );
      await tester.pump();
      expect(find.text('Mechanical Keyboard'), findsNothing);
      expect(find.text(r'Total $99.98'), findsOneWidget);

      await tester.tap(find.text('Place order'));
      await tester.pumpAndSettle();
      expect(find.text('Order placed: 2 items'), findsOneWidget);
      expect(find.byTooltip('Cart (0)'), findsOneWidget);
    });

    // #docregion select-test
    testWidgets('select rebuilds only when the selected value changes', (
      tester,
    ) async {
      var earbudsBuilds = 0;
      var keyboardBuilds = 0;

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => CartModel(),
          child: app(
            Column(
              children: [
                Builder(
                  builder: (context) {
                    earbudsBuilds++;
                    final n = context.select(
                      (CartModel cart) => cart.quantityOf('p1'),
                    );
                    return Text('Earbuds: $n');
                  },
                ),
                Builder(
                  builder: (context) {
                    keyboardBuilds++;
                    final n = context.select(
                      (CartModel cart) => cart.quantityOf('p2'),
                    );
                    return Text('Keyboards: $n');
                  },
                ),
                Builder(
                  builder: (context) => TextButton(
                    onPressed: () => context.read<CartModel>().add(earbuds),
                    child: const Text('Add earbuds'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Add earbuds'));
      await tester.pump();

      expect(find.text('Earbuds: 1'), findsOneWidget);
      expect(earbudsBuilds, 2);
      expect(keyboardBuilds, 1); // its quantity did not change
    });
    // #enddocregion select-test

    testWidgets('watch in a callback is reported', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => CartModel(),
          child: app(
            Builder(
              builder: (context) => TextButton(
                // Wrong: watch belongs in build. Use read here.
                onPressed: () => context.watch<CartModel>().add(earbuds),
                child: const Text('Add'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Add'));
      expect(
        '${tester.takeException()}',
        contains(
          'Tried to listen to a value exposed with provider, '
          'from outside of the widget tree.',
        ),
      );
    });

    testWidgets('a provider must be above the widget that reads it', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Text('${context.watch<CartModel>().count}'),
          ),
        ),
      );
      final error = tester.takeException();
      expect(error, isA<ProviderNotFoundException>());
      expect(
        '$error',
        contains('Could not find the correct Provider<CartModel>'),
      );
    });

    testWidgets('a ChangeNotifier needs ChangeNotifierProvider', (
      tester,
    ) async {
      await tester.pumpWidget(
        Provider<CartModel>(
          create: (_) => CartModel(),
          child: app(
            Builder(
              builder: (context) => Text('${context.watch<CartModel>().count}'),
            ),
          ),
        ),
      );
      expect(
        '${tester.takeException()}',
        contains(
          'Tried to use Provider with a subtype of Listenable/Stream '
          '(CartModel).',
        ),
      );
    });
  });
}
