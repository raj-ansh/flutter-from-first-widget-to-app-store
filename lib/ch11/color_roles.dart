import 'package:material_ui/material_ui.dart';

/// Shows the main color roles of the current theme as pairs of a
/// background color and the color meant for text on it.
class ColorRolesPage extends StatelessWidget {
  const ColorRolesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // #docregion roles
    final scheme = Theme.of(context).colorScheme;
    final roles = [
      ('primary', scheme.primary, scheme.onPrimary),
      ('primaryContainer', scheme.primaryContainer, scheme.onPrimaryContainer),
      ('secondary', scheme.secondary, scheme.onSecondary),
      ('tertiary', scheme.tertiary, scheme.onTertiary),
      ('error', scheme.error, scheme.onError),
      ('surface', scheme.surface, scheme.onSurface),
      ('surfaceContainer', scheme.surfaceContainer, scheme.onSurfaceVariant),
    ];
    // #enddocregion roles
    return Scaffold(
      appBar: AppBar(title: const Text('Color roles')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (name, background, foreground) in roles)
            Container(
              height: 56,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Text(name, style: TextStyle(color: foreground)),
            ),
        ],
      ),
    );
  }
}
