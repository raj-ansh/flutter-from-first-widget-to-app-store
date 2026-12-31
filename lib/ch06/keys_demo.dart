import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: KeysDemo()));

// #docregion tile
/// A tile with its own state: whether it is checked.
class TaskTile extends StatefulWidget {
  const TaskTile({super.key, required this.title});

  final String title;

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      title: Text(widget.title),
      value: _done,
      onChanged: (v) => setState(() => _done = v ?? false),
    );
  }
}
// #enddocregion tile

class KeysDemo extends StatefulWidget {
  const KeysDemo({super.key});

  @override
  State<KeysDemo> createState() => _KeysDemoState();
}

class _KeysDemoState extends State<KeysDemo> {
  final List<String> _tasks = ['Buy milk', 'Call the bank', 'Book flights'];
  bool _useKeys = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keys'),
        actions: [
          IconButton(
            tooltip: 'Remove first task',
            icon: const Icon(Icons.delete_outline),
            onPressed: _tasks.isEmpty
                ? null
                : () => setState(() => _tasks.removeAt(0)),
          ),
        ],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Use keys'),
            value: _useKeys,
            onChanged: (v) => setState(() => _useKeys = v),
          ),
          const Divider(),
          // #docregion list
          for (final task in _tasks)
            TaskTile(
              // With a key, Flutter matches each State to the right task.
              key: _useKeys ? ValueKey(task) : null,
              title: task,
            ),
          // #enddocregion list
        ],
      ),
    );
  }
}
