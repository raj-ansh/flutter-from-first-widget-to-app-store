import 'package:fcr_code/ch04/payment.dart';
import 'package:fcr_code/ch14/cart_model.dart';
import 'package:fcr_code/ch18/platform_actions.dart';
import 'package:fcr_code/ch19/localized_app.dart' show sampleCart;
import 'package:fcr_code/ch20/checkout_service.dart' show Analytics;
import 'package:fcr_code/solutions/ch20_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockVerifyingService extends Mock implements VerifyingCheckoutService {}

/// A mock for a function: mocktail mocks its call() method.
class MockLaunch extends Mock {
  Future<bool> call(Uri uri);
}

void main() {
  // #docregion table-test
  group('messageFor', () {
    final cases = <(String, PaymentResult, String)>[
      (
        'success',
        const PaymentSuccess('TX-7'),
        'Payment received. Reference: TX-7',
      ),
      (
        'declined, can retry',
        const PaymentDeclined('Insufficient funds', canRetry: true),
        'Declined: Insufficient funds. Please try another card.',
      ),
      (
        'declined for good',
        const PaymentDeclined('Card expired'),
        'Declined: Card expired.',
      ),
      (
        'requires action',
        PaymentRequiresAction(Uri.parse('https://bank.example/verify')),
        'Please confirm the payment at bank.example.',
      ),
      (
        'failed',
        PaymentFailed(Exception('timeout')),
        'Something went wrong. You have not been charged.',
      ),
    ];

    for (final (name, result, expected) in cases) {
      test(name, () => expect(messageFor(result), expected));
    }
  });
  // #enddocregion table-test

  group('Exercise 20.3', () {
    late MockVerifyingService service;
    late MockLaunch launch;
    late CartModel cart;
    final bank = Uri.parse('https://bank.example/verify?tx=42');

    setUpAll(() {
      registerFallbackValue(CartModel());
      registerFallbackValue(Uri());
    });

    setUp(() {
      service = MockVerifyingService();
      launch = MockLaunch();
      cart = sampleCart();
      when(() => service.checkout(any(), card: any(named: 'card'))).thenThrow(
        BankVerificationRequired(
          'Please confirm the payment at bank.example.',
          bank,
        ),
      );
    });

    Future<void> payAndVerify(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: VerifyingCheckoutPage(
            cart: cart,
            service: service,
            actions: PlatformActions(launch: launch.call),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '4000 0000 0000 3220');
      await tester.tap(find.textContaining('Pay'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm with your bank'));
      await tester.pumpAndSettle();
    }

    // #docregion verify-test
    testWidgets('the button opens the bank\'s link', (tester) async {
      when(() => launch(any())).thenAnswer((_) async => true);
      await payAndVerify(tester);

      verify(() => service.checkout(cart, card: '4000 0000 0000 3220'))
          .called(1);
      verify(() => launch(bank)).called(1); // the exact link, once
      expect(cart.isEmpty, isFalse); // nothing was charged yet
    });

    testWidgets('without a browser, the page says where to go', (tester) async {
      when(() => launch(any())).thenAnswer((_) async => false);
      await payAndVerify(tester);
      expect(
        find.text('Open bank.example in a browser to confirm.'),
        findsOneWidget,
      );
    });
    // #enddocregion verify-test
  });

  test('the real service reports the link', () async {
    final service = VerifyingCheckoutService(
      FakePaymentGateway(),
      _NoAnalytics(),
    );
    await expectLater(
      service.checkout(sampleCart(), card: '4000 0000 0000 3220'),
      throwsA(
        isA<BankVerificationRequired>().having(
          (e) => e.url.host,
          'host',
          'bank.example',
        ),
      ),
    );
  });
}

class _NoAnalytics implements Analytics {
  @override
  void log(String event, Map<String, Object> parameters) {}
}
