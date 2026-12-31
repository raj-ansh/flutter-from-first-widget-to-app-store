import 'package:flutter/services.dart' show appFlavor;
import 'package:material_ui/material_ui.dart';

import 'app_config.dart';

/// Shows how this build was configured. Try it with
///   flutter run --dart-define-from-file=config/prod.json
class BuildInfoPage extends StatelessWidget {
  const BuildInfoPage({super.key, this.config});

  final AppConfig? config;

  @override
  Widget build(BuildContext context) {
    final config = this.config ?? AppConfig.fromEnvironment();
    final problems = config.problems();
    return Scaffold(
      appBar: AppBar(title: const Text('Build information')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Version'),
            subtitle: Text(appVersionLabel()),
          ),
          ListTile(
            title: const Text('Environment'),
            subtitle: Text(config.environment.name),
          ),
          ListTile(
            title: const Text('Server'),
            subtitle: Text('${config.apiUrl}'),
          ),
          const ListTile(
            title: Text('Flavor'),
            subtitle: Text(appFlavor ?? 'none'),
          ),
          for (final problem in problems)
            ListTile(
              leading: const Icon(Icons.warning_amber),
              title: Text(problem),
            ),
        ],
      ),
    );
  }
}
