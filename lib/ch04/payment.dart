/// Chapter 4 real-world example: modeling payment outcomes with a sealed
/// class hierarchy and handling them with exhaustive pattern matching.
library;

// #docregion results
/// Every possible outcome of a payment attempt.
///
/// `sealed` means all subtypes are declared in this library, so the
/// compiler can check that a `switch` handles every case.
sealed class PaymentResult {
  const PaymentResult();
}

final class PaymentSuccess extends PaymentResult {
  const PaymentSuccess(this.transactionId);
  final String transactionId;
}

final class PaymentDeclined extends PaymentResult {
  const PaymentDeclined(this.reason, {this.canRetry = false});
  final String reason;
  final bool canRetry;
}

final class PaymentRequiresAction extends PaymentResult {
  const PaymentRequiresAction(this.verificationUrl);
  final Uri verificationUrl;
}

final class PaymentFailed extends PaymentResult {
  const PaymentFailed(this.error);
  final Object error;
}
// #enddocregion results

// #docregion gateway
/// The contract every payment provider must fulfill.
///
/// `interface` lets other libraries implement it but not extend it, so
/// the class can evolve without breaking hidden subclasses.
abstract interface class PaymentGateway {
  Future<PaymentResult> charge({
    required int amountCents,
    required String card,
  });
}

/// A fake gateway for development and tests: the card number decides the
/// outcome, which makes every branch easy to reproduce.
final class FakePaymentGateway implements PaymentGateway {
  int _counter = 0;

  @override
  Future<PaymentResult> charge({
    required int amountCents,
    required String card,
  }) async {
    if (amountCents <= 0) {
      return PaymentFailed(ArgumentError.value(amountCents, 'amountCents'));
    }
    return switch (card) {
      '4000 0000 0000 0002' => const PaymentDeclined(
        'Insufficient funds',
        canRetry: true,
      ),
      '4000 0000 0000 0069' => const PaymentDeclined('Card expired'),
      '4000 0000 0000 3220' => PaymentRequiresAction(
        Uri.parse('https://bank.example/verify'),
      ),
      _ => PaymentSuccess('TX-${++_counter}'),
    };
  }
}
// #enddocregion gateway

// #docregion message
/// Turns a result into the message shown to the customer.
String messageFor(PaymentResult result) => switch (result) {
  PaymentSuccess(:final transactionId) =>
    'Payment received. Reference: $transactionId',
  PaymentDeclined(:final reason, canRetry: true) =>
    'Declined: $reason. Please try another card.',
  PaymentDeclined(:final reason) => 'Declined: $reason.',
  PaymentRequiresAction(:final verificationUrl) =>
    'Please confirm the payment at ${verificationUrl.host}.',
  PaymentFailed() => 'Something went wrong. You have not been charged.',
};
// #enddocregion message
