import 'dart:async';

import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: LifecycleDemo()));

/// Shows a clock widget that can be removed, to observe its lifecycle.
class LifecycleDemo extends StatefulWidget {
  const LifecycleDemo({super.key});

  @override
  State<LifecycleDemo> createState() => _LifecycleDemoState();
}

class _LifecycleDemoState extends State<LifecycleDemo> {
  bool _showClock = true;
  bool _use24h = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('State lifecycle')),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Show clock'),
            value: _showClock,
            onChanged: (v) => setState(() => _showClock = v),
          ),
          SwitchListTile(
            title: const Text('24-hour format'),
            value: _use24h,
            onChanged: (v) => setState(() => _use24h = v),
          ),
          if (_showClock) LiveClock(use24h: _use24h),
        ],
      ),
    );
  }
}

// #docregion clock
class LiveClock extends StatefulWidget {
  const LiveClock({super.key, required this.use24h});

  final bool use24h;

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState(); // always call super first
    debugPrint('initState');
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs after initState and whenever an inherited widget this State
    // depends on (such as Theme or MediaQuery) changes.
    debugPrint('didChangeDependencies');
  }

  @override
  void didUpdateWidget(LiveClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The parent rebuilt us with a new configuration.
    if (oldWidget.use24h != widget.use24h) {
      debugPrint('didUpdateWidget: use24h is now ${widget.use24h}');
    }
  }

  @override
  void dispose() {
    debugPrint('dispose');
    _timer?.cancel(); // release resources; otherwise the timer leaks
    super.dispose(); // always call super last
  }

  String _format(DateTime t) {
    final hour = widget.use24h ? t.hour : (t.hour % 12 == 0 ? 12 : t.hour % 12);
    String two(int n) => n.toString().padLeft(2, '0');
    final suffix = widget.use24h ? '' : (t.hour < 12 ? ' AM' : ' PM');
    return '${two(hour)}:${two(t.minute)}:${two(t.second)}$suffix';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        _format(_now),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}

// #enddocregion clock
