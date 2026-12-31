import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../ch14/cart_model.dart';
import '../l10n/app_localizations.dart';

// #docregion money
/// Formats cents in US dollars the way the current language writes
/// money: "$49.99" in English, "49,99 $" in Spanish.
String formatUsd(BuildContext context, int cents) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat.simpleCurrency(
    locale: locale,
    name: 'USD',
  ).format(cents / 100);
}
// #enddocregion money

/// The languages the app offers, each named in its own language.
const languages = {'en': 'English', 'es': 'Español', 'ar': 'العربية'};

class CartSummaryPage extends StatelessWidget {
  const CartSummaryPage({
    super.key,
    required this.cart,
    required this.onLocaleChanged,
    this.today,
  });

  final CartModel cart;
  final ValueChanged<Locale?> onLocaleChanged;

  /// Injected by tests; the real app uses the current date.
  final DateTime? today;

  // #docregion build
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final arrives = (today ?? DateTime.now()).add(const Duration(days: 3));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.cartTitle),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.translate),
            tooltip: l.language,
            onSelected: (code) =>
                onLocaleChanged(code == 'system' ? null : Locale(code)),
            itemBuilder: (context) => [
              PopupMenuItem(value: 'system', child: Text(l.systemLanguage)),
              for (final MapEntry(:key, :value) in languages.entries)
                PopupMenuItem(value: key, child: Text(value)),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) => ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 8, 16),
          children: [
            Semantics(
              header: true,
              child: Text(
                l.cartItemCount(cart.count),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            for (final line in cart.lines) _CartLineRow(cart, line),
          ],
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: cart,
        builder: (context, _) => _CheckoutBar(
          total: l.cartTotal(cart.totalCents / 100),
          arrives: l.deliveryEstimate(arrives),
          checkout: l.checkout,
          enabled: !cart.isEmpty,
        ),
      ),
    );
  }
  // #enddocregion build
}

// #docregion row
class _CartLineRow extends StatelessWidget {
  const _CartLineRow(this.cart, this.line);

  final CartModel cart;
  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = line.product.name;
    void change(int by) => cart.setQuantity(line.product, line.quantity + by);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          // One semantics node: "Desk Lamp, Quantity: 2, $69.00".
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.bodyLarge),
                  Text(l.quantity(line.quantity)),
                  Text(formatUsd(context, line.totalCents)),
                ],
              ),
            ),
          ),
          // Tooltips give icon buttons their screen reader labels.
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: l.decreaseQuantity(name),
            onPressed: () => change(-1),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: l.increaseQuantity(name),
            onPressed: () => change(1),
          ),
        ],
      ),
    );
  }
}
// #enddocregion row

// #docregion bar
class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({
    required this.total,
    required this.arrives,
    required this.checkout,
    required this.enabled,
  });

  final String total;
  final String arrives;
  final String checkout;
  final bool enabled;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A live region: screen readers announce the new total when
          // it changes, without moving focus.
          Semantics(
            liveRegion: true,
            child: Text(total, style: Theme.of(context).textTheme.titleLarge),
          ),
          Text(arrives),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: enabled ? () {} : null,
            child: Text(checkout),
          ),
        ],
      ),
    ),
  );
}
// #enddocregion bar
