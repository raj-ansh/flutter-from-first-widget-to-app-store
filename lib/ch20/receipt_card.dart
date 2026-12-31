import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'checkout_service.dart';

// #docregion card
/// The confirmation shown after a successful checkout.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.receipt});

  final Receipt receipt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final money = NumberFormat.simpleCurrency(name: 'USD');
    final paid = DateFormat.yMMMd().add_jm().format(receipt.paidAt);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text('Payment received', style: theme.textTheme.titleLarge),
            Text(
              money.format(receipt.amountCents / 100),
              style: theme.textTheme.headlineMedium,
            ),
            const Divider(height: 32),
            _Row('Items', '${receipt.itemCount}'),
            _Row('Reference', receipt.reference),
            _Row('Paid', paid),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(width: 16),
        // The value takes the rest of the row and wraps if it must.
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
// #enddocregion card
