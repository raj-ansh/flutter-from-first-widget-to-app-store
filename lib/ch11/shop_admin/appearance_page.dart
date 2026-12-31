import 'package:material_ui/material_ui.dart';

import '../../ch09/orders.dart';
import '../local_theme.dart';
import '../status_colors.dart';

// #docregion settings
/// The theme mode the user chose. The app listens to it.
class ThemeSettings extends ValueNotifier<ThemeMode> {
  ThemeSettings([super.value = ThemeMode.system]);
}
// #enddocregion settings

/// Lets the user pick light, dark or the system setting, and previews the
/// themed components.
class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key, required this.settings});

  final ThemeSettings settings;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Theme', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        // #docregion picker
        ValueListenableBuilder(
          valueListenable: settings,
          builder: (context, mode, _) => SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto),
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode),
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode),
                label: Text('Dark'),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (selection) => settings.value = selection.first,
          ),
        ),
        // #enddocregion picker
        const SizedBox(height: 24),
        const ThemePreview(),
      ],
    );
  }
}

/// A few themed components, for checking a theme at a glance.
class ThemePreview extends StatefulWidget {
  const ThemePreview({super.key});

  @override
  State<ThemePreview> createState() => _ThemePreviewState();
}

class _ThemePreviewState extends State<ThemePreview> {
  bool _alerts = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(
                  'Order statuses',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final status in OrderStatus.values)
                      StatusChip(status: status),
                  ],
                ),
                const TextField(
                  decoration: InputDecoration(labelText: 'Customer'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Low-stock alerts'),
                  value: _alerts,
                  onChanged: (value) => setState(() => _alerts = value),
                ),
                FilledButton(onPressed: () {}, child: const Text('Save')),
              ],
            ),
          ),
        ),
        DangerZoneCard(onDelete: () {}),
      ],
    );
  }
}
