import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: CounterPage()));

// #docregion counter
class CounterPage extends StatefulWidget {
  const CounterPage({super.key, this.step = 1});

  /// Configuration from the parent: immutable, lives on the widget.
  final int step;

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  /// Mutable state: lives on the State object and survives rebuilds.
  int _count = 0;

  void _increment() {
    setState(() {
      _count += widget.step; // `widget` gives access to the configuration
    });
  }

  void _reset() => setState(() => _count = 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Counter'),
        actions: [
          IconButton(
            onPressed: _count == 0 ? null : _reset, // null disables it
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset',
          ),
        ],
      ),
      body: Center(
        child: Text('$_count', style: Theme.of(context).textTheme.displayLarge),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _increment,
        tooltip: 'Increment by ${widget.step}',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// #enddocregion counter
