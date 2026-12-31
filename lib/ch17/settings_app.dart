import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ch11/app_theme.dart';
import '../ch13/onboarding.dart';
import 'settings_store.dart';

// #docregion main
/// How an app starts with saved settings: read them before runApp(), so
/// the first frame already has the right theme and the right first page.
Future<void> runSettingsApp() async {
  WidgetsFlutterBinding.ensureInitialized(); // plugins need the binding
  final settings = AppSettings(SettingsStore());
  await settings.load();
  runApp(SettingsApp(settings: settings));
}
// #enddocregion main

// #docregion app
class SettingsApp extends StatefulWidget {
  const SettingsApp({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<SettingsApp> createState() => _SettingsAppState();
}

class _SettingsAppState extends State<SettingsApp> {
  late final GoRouter _router = GoRouter(
    refreshListenable: widget.settings, // re-run redirect on changes
    redirect: (context, state) {
      final done = widget.settings.onboardingDone;
      final atWelcome = state.matchedLocation == '/welcome';
      if (!done && !atWelcome) return '/welcome';
      if (done && atWelcome) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => HomePage(settings: widget.settings),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) =>
            OnboardingFlow(onFinished: widget.settings.completeOnboarding),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: widget.settings.themeMode, // saved across restarts
        routerConfig: _router,
      ),
    );
  }
}
// #enddocregion app

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shop settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Theme'),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => settings.setThemeMode(s.single),
            ),
          ],
        ),
      ),
    );
  }
}

/// For the example browser: loads the settings, then shows the app.
class SettingsDemo extends StatefulWidget {
  const SettingsDemo({super.key});

  @override
  State<SettingsDemo> createState() => _SettingsDemoState();
}

class _SettingsDemoState extends State<SettingsDemo> {
  final _settings = AppSettings(SettingsStore());
  late final Future<void> _loaded = _settings.load();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _loaded,
    builder: (context, snapshot) => switch (snapshot.connectionState) {
      ConnectionState.done => SettingsApp(settings: _settings),
      _ => const Center(child: CircularProgressIndicator()),
    },
  );
}
