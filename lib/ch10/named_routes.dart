import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';

// #docregion app
/// Named routes: a fixed table, generated routes for paths with an ID,
/// and a page for unknown names.
class NamedRoutesApp extends StatelessWidget {
  const NamedRoutesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: '/',
      routes: {
        '/': (context) => const _HomePage(),
        '/about': (context) => const _TextPage('About this shop'),
      },
      // Called for names that are not in the routes table.
      onGenerateRoute: (settings) {
        final uri = Uri.parse(settings.name ?? '');
        if (uri.pathSegments case ['product', final id]) {
          final product = sampleProducts.where((p) => p.id == id).firstOrNull;
          if (product != null) {
            return MaterialPageRoute(
              settings: settings, // keeps the name for observers
              builder: (context) => _TextPage(product.name),
            );
          }
        }
        return null; // falls through to onUnknownRoute
      },
      onUnknownRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (context) => _TextPage('No page called ${settings.name}'),
      ),
    );
  }
}
// #enddocregion app

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Named routes')),
      body: ListView(
        children: [
          // #docregion navigate
          ListTile(
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, '/about'),
          ),
          ListTile(
            title: const Text('Product p2'),
            onTap: () => Navigator.pushNamed(context, '/product/p2'),
          ),
          ListTile(
            title: const Text('A broken link'),
            onTap: () => Navigator.pushNamed(context, '/missing'),
          ),
          // #enddocregion navigate
        ],
      ),
    );
  }
}

class _TextPage extends StatelessWidget {
  const _TextPage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(child: Text(text)),
    );
  }
}
