import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'ch12/assets_demo.dart';

/// Entry point of the example browser.
///
/// Run `flutter run` to browse every example in the book.
/// You can also run a single example directly, for example:
///   flutter run -t lib/ch06/counter_page.dart
void main() {
  registerFontLicenses();
  runApp(const ExampleBrowserApp());
}

class ExampleBrowserApp extends StatelessWidget {
  const ExampleBrowserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter: From First Widget to App Store',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0B6BCB)),
      home: const ExampleListPage(),
    );
  }
}

class ExampleListPage extends StatelessWidget {
  const ExampleListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book examples')),
      body: ListView.builder(
        itemCount: examples.length,
        itemBuilder: (context, index) {
          final example = examples[index];
          return ListTile(
            leading: CircleAvatar(child: Text('${example.chapter}')),
            title: Text(example.title),
            onTap: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: example.builder)),
          );
        },
      ),
    );
  }
}
