import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: ButtonsDemo()));

class ButtonsDemo extends StatefulWidget {
  const ButtonsDemo({super.key});

  @override
  State<ButtonsDemo> createState() => _ButtonsDemoState();
}

class _ButtonsDemoState extends State<ButtonsDemo> {
  String _last = 'none';
  bool _enabled = true;
  bool _favorite = false;

  void _pressed(String name) => setState(() => _last = name);

  @override
  Widget build(BuildContext context) {
    // A null callback disables a button.
    VoidCallback? on(String name) => _enabled ? () => _pressed(name) : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Buttons')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Last pressed: $_last'),
          SwitchListTile(
            title: const Text('Buttons enabled'),
            value: _enabled,
            onChanged: (v) => setState(() => _enabled = v),
          ),
          // #docregion material
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: on('Filled'),
                child: const Text('Filled'),
              ),
              FilledButton.tonal(
                onPressed: on('Tonal'),
                child: const Text('Tonal'),
              ),
              ElevatedButton(
                onPressed: on('Elevated'),
                child: const Text('Elevated'),
              ),
              OutlinedButton(
                onPressed: on('Outlined'),
                child: const Text('Outlined'),
              ),
              TextButton(onPressed: on('Text'), child: const Text('Text')),
            ],
          ),
          // #enddocregion material
          const SizedBox(height: 16),
          // #docregion icons
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: on('Checkout'),
                icon: const Icon(Icons.shopping_cart_checkout),
                label: const Text('Checkout'),
              ),
              IconButton(
                onPressed: on('Share'),
                icon: const Icon(Icons.share),
                tooltip: 'Share',
              ),
              IconButton.filledTonal(
                isSelected: _favorite,
                onPressed: () => setState(() => _favorite = !_favorite),
                icon: const Icon(Icons.favorite_border),
                selectedIcon: const Icon(Icons.favorite),
                tooltip: 'Favorite',
              ),
            ],
          ),
          // #enddocregion icons
          const SizedBox(height: 16),
          // #docregion styled
          FilledButton(
            onPressed: on('Delete'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Delete account'),
          ),
          // #enddocregion styled
          const SizedBox(height: 16),
          // #docregion cupertino
          CupertinoButton.filled(
            onPressed: on('Cupertino'),
            child: const Text('Cupertino button'),
          ),
          // #enddocregion cupertino
        ],
      ),
    );
  }
}
