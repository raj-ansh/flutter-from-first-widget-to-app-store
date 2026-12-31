import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../ch04/payment.dart';
import '../ch14/cart_model.dart';
import '../ch19/localized_app.dart' show sampleCart;
import 'checkout_service.dart';
import 'receipt_card.dart';

// #docregion page
/// Pays for the cart, then shows the receipt.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.cart, required this.service});

  final CartModel cart;
  final CheckoutService service;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _card = TextEditingController();
  bool _paying = false;
  String? _error;
  Receipt? _receipt;

  @override
  void dispose() {
    _card.dispose();
    super.dispose();
  }

  // #docregion pay
  Future<void> _pay() async {
    setState(() {
      _paying = true;
      _error = null;
    });
    try {
      final receipt = await widget.service.checkout(
        widget.cart,
        card: _card.text,
      );
      if (mounted) setState(() => _receipt = receipt);
    } on CheckoutException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }
  // #enddocregion pay

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt;
    final total = NumberFormat.simpleCurrency(name: 'USD')
        .format(widget.cart.totalCents / 100);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (receipt != null)
            ReceiptCard(receipt: receipt)
          else ...[
            Text(
              '${itemCount(widget.cart.count)}, $total',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('card'),
              controller: _card,
              enabled: !_paying,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Card number',
                helperText: 'Test card that is declined: 4000 0000 0000 0002',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 16),
            // #docregion button
            FilledButton(
              onPressed: _paying || widget.cart.isEmpty ? null : _pay,
              child: _paying
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('Pay $total'),
            ),
            // #enddocregion button
          ],
        ],
      ),
    );
  }
}
// #enddocregion page

/// Waits before answering, like a real payment provider.
class SlowGateway implements PaymentGateway {
  SlowGateway(this._inner, this.delay);

  final PaymentGateway _inner;
  final Duration delay;

  @override
  Future<PaymentResult> charge({
    required int amountCents,
    required String card,
  }) async {
    await Future<void>.delayed(delay);
    return _inner.charge(amountCents: amountCents, card: card);
  }
}

/// Analytics that only prints, for the example app.
class DebugAnalytics implements Analytics {
  @override
  void log(String event, Map<String, Object> parameters) =>
      debugPrint('analytics: $event $parameters');
}

/// The catalog entry: checkout with Chapter 4's fake payment provider.
class CheckoutDemo extends StatefulWidget {
  const CheckoutDemo({super.key});

  @override
  State<CheckoutDemo> createState() => _CheckoutDemoState();
}

class _CheckoutDemoState extends State<CheckoutDemo> {
  final _cart = sampleCart();
  final _service = CheckoutService(
    SlowGateway(FakePaymentGateway(), const Duration(seconds: 1)),
    DebugAnalytics(),
  );

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CheckoutPage(cart: _cart, service: _service);
}
