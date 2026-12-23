import 'package:fcr_code/ch04/payment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final gateway = FakePaymentGateway();

  test('successful charges get increasing transaction ids', () async {
    final first = await gateway.charge(amountCents: 100, card: '4242');
    final second = await gateway.charge(amountCents: 100, card: '4242');
    expect(first, isA<PaymentSuccess>());
    expect((second as PaymentSuccess).transactionId, 'TX-2');
  });

  test('retryable declines suggest another card', () async {
    final r = await gateway.charge(
      amountCents: 100,
      card: '4000 0000 0000 0002',
    );
    expect(messageFor(r), contains('try another card'));
  });

  test('non-positive amounts fail without charging', () async {
    final r = await gateway.charge(amountCents: -5, card: '4242');
    expect(r, isA<PaymentFailed>());
    expect(messageFor(r), contains('not been charged'));
  });
}
