import 'package:fcr_code/ch10/dialogs_demo.dart';
import 'package:fcr_code/ch10/named_routes.dart';
import 'package:fcr_code/ch10/navigator_basics.dart';
import 'package:fcr_code/ch10/shop_router/app_router.dart';
import 'package:fcr_code/ch10/shop_router/auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Navigator', () {
    testWidgets('a pushed page returns a result to its caller', (tester) async {
      final observer = LoggingNavigatorObserver();
      await tester.pumpWidget(
        MaterialApp(
          home: const ProductListPage(),
          navigatorObservers: [observer],
        ),
      );
      await tester.tap(find.text('Wireless Earbuds'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More'));
      await tester.pump();
      await tester.tap(find.text('Add to cart'));
      await tester.pumpAndSettle();

      expect(find.text('Products (2 in cart)'), findsOneWidget);
      expect(find.text('Added 2 × Wireless Earbuds'), findsOneWidget);
      expect(observer.log.where((e) => e.startsWith('pop')), hasLength(1));
    });

    testWidgets('the back button returns null', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ProductListPage()));
      await tester.tap(find.text('Wireless Earbuds'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Products (0 in cart)'), findsOneWidget);
    });

    testWidgets('named, generated and unknown routes', (tester) async {
      await tester.pumpWidget(const NamedRoutesApp());
      await tester.tap(find.text('Product p2'));
      await tester.pumpAndSettle();
      expect(find.text('Mechanical Keyboard'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('A broken link'));
      await tester.pumpAndSettle();
      expect(find.text('No page called /missing'), findsOneWidget);
    });
  });

  group('Dialogs', () {
    String status(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('status'))).data!;

    testWidgets('a dialog returns the chosen action', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: DialogsDemo()));
      await tester.tap(find.text('Delete address'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(status(tester), 'Address deleted');

      await tester.tap(find.text('Delete address'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10)); // outside the dialog
      await tester.pumpAndSettle();
      expect(status(tester), 'Address kept');
    });

    testWidgets('a bottom sheet returns the selected option', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: DialogsDemo()));
      await tester.tap(find.text('Sort products'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Price: low to high'));
      await tester.pumpAndSettle();
      expect(status(tester), 'Sorted by price: low to high');
    });

    testWidgets('a menu item runs its action', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: DialogsDemo()));
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(status(tester), 'Share chosen');
    });
  });

  // #docregion redirect-tests
  group('shopRedirect', () {
    test('sends signed-out users to login and remembers the target', () {
      expect(
        shopRedirect(signedIn: false, location: Uri.parse('/orders/1043')),
        '/login?from=%2Forders%2F1043',
      );
    });

    test('sends signed-in users back from login', () {
      expect(
        shopRedirect(
          signedIn: true,
          location: Uri.parse('/login?from=%2Forders%2F1043'),
        ),
        '/orders/1043',
      );
      expect(
        shopRedirect(signedIn: true, location: Uri.parse('/login')),
        '/catalog',
      );
    });

    test('allows everything else', () {
      expect(
        shopRedirect(signedIn: true, location: Uri.parse('/account')),
        isNull,
      );
    });
  });
  // #enddocregion redirect-tests

  group('ShopRouter', () {
    late AuthState auth;
    late GoRouter router;

    Future<void> pumpShop(WidgetTester tester, {bool signedIn = true}) async {
      auth = AuthState();
      if (signedIn) auth.signIn();
      router = createShopRouter(auth);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
    }

    String location() => router.state.uri.toString();

    // #docregion router-tests
    testWidgets('a deep link survives the sign-in detour', (tester) async {
      await pumpShop(tester, signedIn: false);
      router.go('/orders/1043'); // as if the OS opened a link
      await tester.pumpAndSettle();
      expect(location(), '/login?from=%2Forders%2F1043');

      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(location(), '/orders/1043');
      expect(find.text('Details of order #1043'), findsOneWidget);
    });

    testWidgets('each tab keeps its own stack', (tester) async {
      await pumpShop(tester);
      await tester.tap(find.text('Smart Water Bottle'));
      await tester.pumpAndSettle();
      expect(location(), '/catalog/product/p3');

      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shop'));
      await tester.pumpAndSettle();
      expect(location(), '/catalog/product/p3'); // still on the product
    });
    // #enddocregion router-tests

    testWidgets('query parameters filter the catalog', (tester) async {
      await pumpShop(tester);
      router.go('/catalog?category=Audio');
      await tester.pumpAndSettle();
      expect(find.text('Wireless Earbuds'), findsOneWidget);
      expect(find.text('Smart Water Bottle'), findsNothing);
    });

    testWidgets('an invalid order ID redirects to the list', (tester) async {
      await pumpShop(tester);
      router.go('/orders/abc');
      await tester.pumpAndSettle();
      expect(location(), '/orders');
    });

    testWidgets('unknown paths show the error page', (tester) async {
      await pumpShop(tester);
      router.go('/nowhere');
      await tester.pumpAndSettle();
      expect(find.text('Nothing lives at /nowhere.'), findsOneWidget);
    });

    testWidgets('signing out returns to the login page', (tester) async {
      await pumpShop(tester);
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/login');
    });
  });
}
