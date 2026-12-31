import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/ch10/shop_router/auth.dart';
import 'package:fcr_code/solutions/ch10_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Exercise 10.1', () {
    Future<void> openDialog(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(home: CartPage(initialItems: sampleProducts.sublist(0, 2))),
      );
      await tester.tap(find.byTooltip('Remove Wireless Earbuds'));
      await tester.pumpAndSettle();
      expect(find.text('Remove from cart?'), findsOneWidget);
    }

    testWidgets('Remove removes the item', (tester) async {
      await openDialog(tester);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Cart (1)'), findsOneWidget);
      expect(find.text('Removed Wireless Earbuds'), findsOneWidget);
    });

    testWidgets('Keep, or tapping outside, keeps it', (tester) async {
      await openDialog(tester);
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      expect(find.text('Cart (2)'), findsOneWidget);
      expect(find.text('Kept Wireless Earbuds'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove Wireless Earbuds'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10)); // the barrier
      await tester.pumpAndSettle();
      expect(find.text('Remove from cart?'), findsNothing);
      expect(find.text('Cart (2)'), findsOneWidget);
    });
  });

  group('Exercises 10.3 and 10.5', () {
    late AuthState auth;
    late CheckoutState checkout;
    late GoRouter router;

    Future<void> start(
      WidgetTester tester, {
      bool signedIn = true,
      String at = '/catalog',
    }) async {
      auth = AuthState();
      if (signedIn) auth.signIn();
      checkout = CheckoutState();
      router = createNamedShopRouter(auth, checkout, initialLocation: at);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
    }

    String location() =>
        router.routerDelegate.currentConfiguration.uri.toString();

    // #docregion named-test
    testWidgets('goNamed opens the product with its path parameter', (
      tester,
    ) async {
      await start(tester);
      router.goNamed('product', pathParameters: {'id': 'p4'});
      await tester.pumpAndSettle();

      expect(location(), '/catalog/product/p4');
      expect(find.text('Noise-Canceling Headphones'), findsOneWidget);
      // The name builds the same location as the path would.
      expect(
        router.namedLocation('product', pathParameters: {'id': 'p4'}),
        '/catalog/product/p4',
      );
    });
    // #enddocregion named-test

    testWidgets('tapping a product uses the named route', (tester) async {
      await start(tester);
      await tester.tap(find.text('Mechanical Keyboard'));
      await tester.pumpAndSettle();
      expect(location(), '/catalog/product/p2');
    });

    // #docregion rules-test
    test('checkoutRedirect applies each rule', () {
      String? at(
        String path, {
        bool empty = false,
        bool address = false,
        bool payment = false,
      }) => checkoutRedirect(
        path: path,
        cartEmpty: empty,
        hasAddress: address,
        hasPayment: payment,
      );

      expect(at('/catalog', empty: true), isNull); // not in the checkout
      expect(at('/checkout/address', empty: true), '/catalog');
      expect(at('/checkout'), '/checkout/address');
      expect(at('/checkout/address'), isNull);
      expect(at('/checkout/payment'), '/checkout/address');
      expect(at('/checkout/payment', address: true), isNull);
      expect(at('/checkout/review'), '/checkout/address');
      expect(at('/checkout/review', address: true), '/checkout/payment');
      expect(at('/checkout/review', address: true, payment: true), isNull);
    });
    // #enddocregion rules-test

    testWidgets('signing in comes first', (tester) async {
      await start(tester, signedIn: false, at: '/checkout/review');
      expect(location(), '/login?from=%2Fcheckout%2Freview');
    });

    testWidgets('an empty cart goes back to the catalog', (tester) async {
      await start(tester, at: '/checkout/payment');
      expect(location(), '/catalog');
    });

    // #docregion journey-test
    testWidgets('the review step needs the earlier steps', (tester) async {
      await start(tester);
      checkout.add(sampleProducts.first);
      router.go('/checkout/review'); // a deep link straight to the end
      await tester.pumpAndSettle();
      expect(location(), '/checkout/address');

      await tester.enterText(find.byType(TextField), '14 Dock Road');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(location(), '/checkout/payment');

      router.go('/checkout/review'); // still missing the payment
      await tester.pumpAndSettle();
      expect(location(), '/checkout/payment');

      await tester.tap(find.text('Card'));
      await tester.pumpAndSettle();
      expect(location(), '/checkout/review');
      expect(find.text('Deliver to 14 Dock Road'), findsOneWidget);
      expect(find.text(r'Total $49.99'), findsOneWidget);

      await tester.tap(find.text('Place order'));
      await tester.pumpAndSettle();
      expect(location(), '/catalog'); // the empty cart moved us out
      expect(find.text('Order placed'), findsOneWidget);
    });
    // #enddocregion journey-test

    testWidgets('signing out during the checkout asks to sign in', (
      tester,
    ) async {
      await start(tester);
      checkout.add(sampleProducts.first);
      router.go('/checkout/address');
      await tester.pumpAndSettle();
      auth.signOut(); // refreshListenable re-runs the redirect
      await tester.pumpAndSettle();
      expect(location(), startsWith('/login'));
    });
  });
}
