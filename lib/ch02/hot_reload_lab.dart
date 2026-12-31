import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';

// #docregion global
// Top-level and static initializers run only once, when the program starts.
// Hot reload does NOT run them again; hot restart does.
final DateTime appStartedAt = DateTime.now();
// #enddocregion global

void main() => runApp(const MaterialApp(home: HotReloadLab()));

// #docregion lab
class HotReloadLab extends StatefulWidget {
  const HotReloadLab({super.key});

  @override
  State<HotReloadLab> createState() => _HotReloadLabState();
}

class _HotReloadLabState extends State<HotReloadLab> {
  int _taps = 0;
  late final String _createdAt;

  @override
  void initState() {
    super.initState();
    // initState runs once per State object. Hot reload keeps the State,
    // so this line does not run again after a hot reload.
    _createdAt = TimeOfDay.now().toString();
    developer.log('initState called', name: 'ch02.lab');
  }

  void _increment() {
    setState(() => _taps++);
    // debugPrint throttles output so that long logs are not dropped.
    debugPrint('Tapped $_taps times');
  }

  @override
  Widget build(BuildContext context) {
    // build runs again after every hot reload, so edits here appear
    // immediately while _taps keeps its value.
    return Scaffold(
      appBar: AppBar(title: const Text('Hot reload lab')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Taps: $_taps', style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 12),
            Text('State created at $_createdAt'),
            Text('App started at ${appStartedAt.toIso8601String()}'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _increment,
        tooltip: 'Tap me',
        child: const Icon(Icons.touch_app),
      ),
    );
  }
}
// #enddocregion lab
