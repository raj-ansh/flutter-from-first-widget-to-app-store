// Chapter 4 real-world example: run several payments through the fake
// gateway and print the customer-facing messages.
import 'package:fcr_code/ch04/payment.dart';

Future<void> main() async {
  final gateway = FakePaymentGateway();
  const cards = [
    '4242 4242 4242 4242',
    '4000 0000 0000 0002',
    '4000 0000 0000 0069',
    '4000 0000 0000 3220',
  ];
  for (final card in cards) {
    final result = await gateway.charge(amountCents: 4999, card: card);
    print('${card.substring(15)}: ${messageFor(result)}');
  }
  final invalid = await gateway.charge(amountCents: 0, card: cards.first);
  print('zero: ${messageFor(invalid)}');
}
