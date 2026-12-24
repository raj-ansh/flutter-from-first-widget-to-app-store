import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fcr_code/ch04/payment.dart';
import 'package:fcr_code/ch14/cart_model.dart';
import 'package:fcr_code/ch19/localized_app.dart' show sampleCart;
import 'package:fcr_code/ch20/checkout_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// #docregion mocks
class MockPaymentGateway extends Mock implements PaymentGateway {}

class MockAnalytics extends Mock implements Analytics {}
// #enddocregion mocks

/// A fake that remembers events instead of verifying calls.
class RecordingAnalytics implements Analytics {
  final events = <String>[];

  @override
  void log(String event, Map<String, Object> parameters) => events.add(event);
}

const visa = '4242 4242 4242 4242';

void main() {
  // #docregion fake
  group('checkout with the fake gateway', () {
    late CartModel cart;
    late RecordingAnalytics analytics;
    late CheckoutService service;

    setUp(() {
      cart = sampleCart(); // 4 items, $257.49
      analytics = RecordingAnalytics();
      service = CheckoutService(FakePaymentGateway(), analytics);
    });

    test('a successful payment empties the cart', () async {
      final receipt = await service.checkout(cart, card: visa);

      expect(receipt.reference, 'TX-1');
      expect(receipt.amountCents, 25749);
      expect(receipt.itemCount, 4);
      expect(cart.isEmpty, isTrue);
      expect(analytics.events, ['purchase']);
    });

    test('an empty cart is refused', () async {
      await expectLater(
        service.checkout(CartModel(), card: visa),
        throwsA(isA<CheckoutException>()),
      );
    });
  });
  // #enddocregion fake

  // #docregion table
  group('declined cards keep the cart', () {
    final cases = {
      '4000 0000 0000 0002': (canRetry: true, text: 'Insufficient funds'),
      '4000 0000 0000 0069': (canRetry: false, text: 'Card expired'),
    };
    for (final MapEntry(key: card, value: expected) in cases.entries) {
      test(card, () async {
        final cart = sampleCart();
        final service = CheckoutService(
          FakePaymentGateway(),
          RecordingAnalytics(),
        );

        await expectLater(
          service.checkout(cart, card: card),
          throwsA(
            isA<CheckoutException>()
                .having((e) => e.canRetry, 'canRetry', expected.canRetry)
                .having((e) => e.message, 'message', contains(expected.text)),
          ),
        );
        expect(cart.count, 4); // nothing was bought
      });
    }
  });
  // #enddocregion table

  group('checkout with mocks', () {
    late MockPaymentGateway gateway;
    late MockAnalytics analytics;
    late CheckoutService service;

    setUp(() {
      gateway = MockPaymentGateway();
      analytics = MockAnalytics();
      service = CheckoutService(gateway, analytics);
    });

    // #docregion stub
    test('charges the cart total once and logs the purchase', () async {
      when(
        () => gateway.charge(
          amountCents: any(named: 'amountCents'),
          card: any(named: 'card'),
        ),
      ).thenAnswer((_) async => const PaymentSuccess('TX-42'));

      final receipt = await service.checkout(sampleCart(), card: visa);

      expect(receipt.reference, 'TX-42');
      verify(() => gateway.charge(amountCents: 25749, card: visa)).called(1);
      final parameters = verify(() => analytics.log('purchase', captureAny()))
          .captured
          .single;
      expect(parameters, {'amount_cents': 25749, 'items': 4});
    });
    // #enddocregion stub

    // #docregion never
    test('a declined payment logs no purchase', () async {
      when(
        () => gateway.charge(
          amountCents: any(named: 'amountCents'),
          card: any(named: 'card'),
        ),
      ).thenAnswer((_) async => const PaymentDeclined('Card expired'));

      await expectLater(
        service.checkout(sampleCart(), card: visa),
        throwsA(isA<CheckoutException>()),
      );
      verifyNever(() => analytics.log('purchase', any()));
    });
    // #enddocregion never

    // #docregion throws
    test('a gateway that throws becomes a retryable failure', () async {
      when(
        () => gateway.charge(
          amountCents: any(named: 'amountCents'),
          card: any(named: 'card'),
        ),
      ).thenThrow(const SocketException('Network is unreachable'));
      final cart = sampleCart();

      await expectLater(
        service.checkout(cart, card: visa),
        throwsA(
          isA<CheckoutException>().having((e) => e.canRetry, 'canRetry', true),
        ),
      );
      expect(cart.count, 4);
    });
    // #enddocregion throws

    // #docregion clock
    test('the receipt records the time of payment', () async {
      when(
        () => gateway.charge(
          amountCents: any(named: 'amountCents'),
          card: any(named: 'card'),
        ),
      ).thenAnswer((_) async => const PaymentSuccess('TX-7'));
      final noon = DateTime(2026, 12, 23, 12);

      final receipt = await withClock(
        Clock.fixed(noon),
        () => service.checkout(sampleCart(), card: visa),
      );

      expect(receipt.paidAt, noon);
    });
    // #enddocregion clock

    // #docregion timeout
    test('gives up after 20 seconds without an answer', () {
      fakeAsync((async) {
        // The provider never answers.
        when(
          () => gateway.charge(
            amountCents: any(named: 'amountCents'),
            card: any(named: 'card'),
          ),
        ).thenAnswer((_) => Completer<PaymentResult>().future);
        Object? error;

        service
            .checkout(sampleCart(), card: visa)
            .then(
              (_) {},
              onError: (Object e) {
                error = e;
              },
            );

        async.elapse(const Duration(seconds: 19));
        expect(error, isNull); // still waiting
        async.elapse(const Duration(seconds: 2));
        expect(
          error,
          isA<CheckoutException>().having((e) => e.canRetry, 'canRetry', true),
        );
      });
    });
    // #enddocregion timeout

    test('fake time also moves the clock', () {
      fakeAsync((async) {
        when(
          () => gateway.charge(
            amountCents: any(named: 'amountCents'),
            card: any(named: 'card'),
          ),
        ).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(seconds: 3));
          return const PaymentSuccess('TX-8');
        });
        Receipt? receipt;

        service.checkout(sampleCart(), card: visa).then((r) => receipt = r);
        async.elapse(const Duration(seconds: 3));

        expect(receipt!.paidAt, DateTime(2026, 12, 23, 9, 0, 3));
      }, initialTime: DateTime(2026, 12, 23, 9));
    });
  });
}
