import 'package:material_ui/material_ui.dart';

// #docregion danger
/// A card whose filled buttons use the error colors, through a local theme.
class DangerZoneCard extends StatelessWidget {
  const DangerZoneCard({super.key, required this.onDelete});

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Theme(
      // Copy the surrounding theme and change only the colors that the
      // filled buttons in this card use.
      data: theme.copyWith(
        colorScheme: scheme.copyWith(
          primary: scheme.error,
          onPrimary: scheme.onError,
        ),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Text('Danger zone', style: theme.textTheme.titleMedium),
              const Text('Deleting the store removes all orders.'),
              FilledButton(
                onPressed: onDelete,
                child: const Text('Delete store'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// #enddocregion danger
