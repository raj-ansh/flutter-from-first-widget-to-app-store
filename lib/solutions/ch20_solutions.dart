import 'package:clock/clock.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../ch04/payment.dart';
import '../ch09/catalog_page.dart' show CatalogRepository;
import '../ch14/cart_model.dart';
import '../ch14/cart_screen.dart' show CartLines;
import '../ch14/provider_shop.dart' show CatalogTile;
import '../ch18/platform_actions.dart';
import '../ch20/checkout_page.dart';
import '../ch20/checkout_service.dart';
import '../ch20/receipt_card.dart';

// Exercise 20.3 ---------------------------------------------------------

// #docregion exception
/// The bank wants the customer to confirm the payment at [url].
class BankVerificationRequired extends CheckoutException {
  const BankVerificationRequired(super.message, this.url)
    : super(canRetry: true);

  final Uri url;
}
// #enddocregion exception

/// Chapter 20's CheckoutService, which now tells the page where the
/// customer must confirm the payment.
class VerifyingCheckoutService {
  VerifyingCheckoutService(this._gateway, this._analytics);

  final PaymentGateway _gateway;
  final Analytics _analytics;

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
          .timeout(const Duration(seconds: 20));
    } on Exception catch (e) {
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
          paidAt: clock.now(),
        );
      case PaymentDeclined(:final canRetry):
        _analytics.log('payment_declined', {'can_retry': canRetry});
        throw CheckoutException(messageFor(result), canRetry: canRetry);
      // #docregion requires-action
      case PaymentRequiresAction(:final verificationUrl):
        throw BankVerificationRequired(messageFor(result), verificationUrl);
      // #enddocregion requires-action
      case PaymentFailed():
        throw CheckoutException(messageFor(result), canRetry: true);
    }
  }
}

class VerifyingCheckoutPage extends StatefulWidget {
  const VerifyingCheckoutPage({
    super.key,
    required this.cart,
    required this.service,
    this.actions = const PlatformActions(),
  });

  final CartModel cart;
  final VerifyingCheckoutService service;
  final PlatformActions actions;

  @override
  State<VerifyingCheckoutPage> createState() => _VerifyingCheckoutPageState();
}

class _VerifyingCheckoutPageState extends State<VerifyingCheckoutPage> {
  final _card = TextEditingController();
  bool _paying = false;
  String? _error;
  Uri? _verifyAt;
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
      _verifyAt = null;
    });
    try {
      final receipt = await widget.service.checkout(
        widget.cart,
        card: _card.text,
      );
      if (mounted) setState(() => _receipt = receipt);
    } on BankVerificationRequired catch (e) {
      // Before the general case: it is a CheckoutException too.
      if (mounted) setState(() => _verifyAt = e.url);
    } on CheckoutException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  Future<void> _verify(Uri url) async {
    if (!await widget.actions.launch(url) && mounted) {
      setState(() => _error = 'Open ${url.host} in a browser to confirm.');
    }
  }
  // #enddocregion pay

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt;
    final verifyAt = _verifyAt;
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
            TextField(
              key: const ValueKey('card'),
              controller: _card,
              enabled: !_paying,
              decoration: InputDecoration(
                labelText: 'Card number',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 16),
            // #docregion verify-button
            if (verifyAt != null) ...[
              const Text('Your bank needs you to confirm this payment.'),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: const Text('Confirm with your bank'),
                onPressed: () => _verify(verifyAt),
              ),
              const SizedBox(height: 16),
            ],
            // #enddocregion verify-button
            FilledButton(
              onPressed: _paying || widget.cart.isEmpty ? null : _pay,
              child: Text('Pay $total'),
            ),
          ],
        ],
      ),
    );
  }
}

// Exercise 20.5 ---------------------------------------------------------

// #docregion purchase-app
/// The whole purchase in one app: Chapter 14's catalog and cart lines,
/// and Chapter 20's checkout.
class PurchaseApp extends StatelessWidget {
  const PurchaseApp({super.key, required this.catalog, required this.service});

  final CatalogRepository catalog;
  final CheckoutService service;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: catalog),
      Provider.value(value: service),
      ChangeNotifierProvider(create: (_) => CartModel()),
    ],
    child: const MaterialApp(home: PurchaseCatalogScreen()),
  );
}
// #enddocregion purchase-app

class PurchaseCatalogScreen extends StatefulWidget {
  const PurchaseCatalogScreen({super.key});

  @override
  State<PurchaseCatalogScreen> createState() => _PurchaseCatalogScreenState();
}

class _PurchaseCatalogScreenState extends State<PurchaseCatalogScreen> {
  late final _products = context.read<CatalogRepository>().fetchProducts();

  @override
  Widget build(BuildContext context) {
    final count = context.select((CartModel cart) => cart.count);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          IconButton(
            tooltip: 'Cart ($count)',
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PurchaseCart()),
            ),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _products,
        builder: (context, snapshot) => snapshot.hasData
            ? ListView(
                children: [
                  for (final p in snapshot.data!) CatalogTile(product: p),
                ],
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class PurchaseCart extends StatelessWidget {
  const PurchaseCart({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cart')),
    body: const CartLines(),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CheckoutPage(
                cart: context.read<CartModel>(),
                service: context.read<CheckoutService>(),
              ),
            ),
          ),
          child: const Text('Check out'),
        ),
      ),
    ),
  );
}
