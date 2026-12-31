import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: GreetingCardDemo()));

// #docregion card
/// A reusable, configurable widget with no mutable state.
class GreetingCard extends StatelessWidget {
  const GreetingCard({
    super.key,
    required this.name,
    this.message = 'Welcome back!',
    this.onTap,
  });

  final String name;
  final String message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
        ),
        title: Text('Hello, $name'),
        subtitle: Text(message),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
// #enddocregion card

// #docregion demo
class GreetingCardDemo extends StatelessWidget {
  const GreetingCardDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Greeting cards')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const GreetingCard(name: 'Asha'),
          const GreetingCard(name: 'Omar', message: 'You have 3 new orders'),
          GreetingCard(
            name: 'Li',
            onTap: () =>
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Tapped Li'))),
          ),
        ],
      ),
    );
  }
}

// #enddocregion demo
