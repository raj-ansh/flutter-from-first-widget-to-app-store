/// Chapter 20: the checkout that the tests in this chapter exercise. It
/// charges the cart through Chapter 4's PaymentGateway, then empties the
/// cart and returns a receipt.
library;

import 'dart:async';

import 'package:clock/clock.dart';

import '../ch04/payment.dart';
import '../ch14/cart_model.dart';

// #docregion types
/// Proof of a successful payment.
class Receipt {
  const Receipt({
    required this.reference,
    required this.amountCents,
    required this.itemCount,
    required this.paidAt,
  });

  final String reference;
  final int amountCents;
  final int itemCount;
  final DateTime paidAt;
}

/// A checkout that did not go through. [message] is shown to the customer.
class CheckoutException implements Exception {
  const CheckoutException(this.message, {this.canRetry = false});

  final String message;
  final bool canRetry;

  @override
  String toString() => 'CheckoutException: $message';
}

/// Records what customers do, for the shop's statistics.
abstract interface class Analytics {
  void log(String event, Map<String, Object> parameters);
}
// #enddocregion types

// #docregion service
class CheckoutService {
  CheckoutService(
    this._gateway,
    this._analytics, {
    this.timeout = const Duration(seconds: 20),
  });

  final PaymentGateway _gateway;
  final Analytics _analytics;

  /// How long to wait for the payment provider before giving up.
  final Duration timeout;

  /// Charges [card] for the cart. On success the cart is emptied and a
  /// receipt returned; otherwise throws a [CheckoutException] and the
  /// cart is left as it was.
  Future<Receipt> checkout(CartModel cart, {required String card}) async {
    if (cart.isEmpty) {
      throw const CheckoutException('Your cart is empty.');
    }
    final amount = cart.totalCents;
    final items = cart.count;

    PaymentResult result;
    try {
      result = await _gateway
          .charge(amountCents: amount, card: card)
          .timeout(timeout);
    } on Exception catch (e) {
      // No answer in time (TimeoutException), no network, and so on.
      result = PaymentFailed(e);
    }

    switch (result) {
      case PaymentSuccess(:final transactionId):
        cart.clear();
        _analytics.log('purchase', {'amount_cents': amount, 'items': items});
        return Receipt(
          reference: transactionId,
          amountCents: amount,
          itemCount: items,
          paidAt: clock.now(), // a fixed time in tests, the real one in apps
        );
      case PaymentDeclined(:final canRetry):
        _analytics.log('payment_declined', {'can_retry': canRetry});
        throw CheckoutException(messageFor(result), canRetry: canRetry);
      case PaymentRequiresAction() || PaymentFailed():
        throw CheckoutException(messageFor(result), canRetry: true);
    }
  }
}
// #enddocregion service
