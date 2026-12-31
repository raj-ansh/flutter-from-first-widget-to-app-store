import 'dart:async';

import 'package:fcr_code/ch04/payment.dart';
import 'package:fcr_code/ch14/cart_model.dart';
import 'package:fcr_code/ch19/localized_app.dart' show sampleCart;
import 'package:fcr_code/ch20/checkout_page.dart';
import 'package:fcr_code/ch20/checkout_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockCheckoutService extends Mock implements CheckoutService {}

class NoAnalytics implements Analytics {
  @override
  void log(String event, Map<String, Object> parameters) {}
}

const visa = '4242 4242 4242 4242';

void main() {
  late MockCheckoutService service;
  late CartModel cart;

  // #docregion fallback
  setUpAll(() {
    // checkout() takes a CartModel: any() needs an example value of it.
    registerFallbackValue(CartModel());
  });
  // #enddocregion fallback

  setUp(() {
    service = MockCheckoutService();
    cart = sampleCart();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CheckoutPage(cart: cart, service: service),
      ),
    );
  }

  // #docregion loading
  testWidgets('shows progress while paying, then the receipt', (tester) async {
    final payment = Completer<Receipt>(); // we decide when it finishes
    when(() => service.checkout(any(), card: any(named: 'card')))
        .thenAnswer((_) => payment.future);
    await pumpPage(tester);

    await tester.enterText(find.byKey(const ValueKey('card')), visa);
    await tester.tap(find.text('Pay \$257.49'));
    await tester.pump(); // one frame: the page is now waiting

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull); // no second payment
    verify(() => service.checkout(cart, card: visa)).called(1);

    payment.complete(
      Receipt(
        reference: 'TX-1',
        amountCents: 25749,
        itemCount: 4,
        paidAt: DateTime(2026, 12, 23, 14, 30),
      ),
    );
    await tester.pump();

    expect(find.text('Payment received'), findsOneWidget);
    expect(find.text('TX-1'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
  // #enddocregion loading

  // #docregion error
  testWidgets('a declined payment shows the reason and keeps the form', (
    tester,
  ) async {
    when(() => service.checkout(any(), card: any(named: 'card'))).thenAnswer(
      (_) async => throw const CheckoutException('Declined: Card expired.'),
    );
    await pumpPage(tester);

    await tester.enterText(find.byKey(const ValueKey('card')), visa);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Declined: Card expired.'), findsOneWidget);
    expect(find.text('Pay \$257.49'), findsOneWidget); // can try again
  });
  // #enddocregion error

  // #docregion settle
  testWidgets('pumpAndSettle never returns while a spinner turns', (
    tester,
  ) async {
    final payment = Completer<Receipt>();
    when(() => service.checkout(any(), card: any(named: 'card')))
        .thenAnswer((_) => payment.future);
    await pumpPage(tester);
    await tester.tap(find.byType(FilledButton));

    // The progress indicator schedules a frame forever, so "settled"
    // never comes. After 10 minutes of fake time the tester gives up.
    Object? error;
    try {
      await tester.pumpAndSettle();
    } on FlutterError catch (e) {
      error = e;
    }
    expect('$error', contains('pumpAndSettle timed out'));
  });
  // #enddocregion settle

  // #docregion real
  testWidgets('the real service and fake gateway work together', (
    tester,
  ) async {
    final real = CheckoutService(
      SlowGateway(FakePaymentGateway(), const Duration(seconds: 1)),
      NoAnalytics(),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: CheckoutPage(cart: cart, service: real),
      ),
    );

    await tester.enterText(find.byKey(const ValueKey('card')), visa);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle(); // the 1-second delay passes in fake time

    expect(find.text('Payment received'), findsOneWidget);
    expect(cart.isEmpty, isTrue);
  });
  // #enddocregion real
}
