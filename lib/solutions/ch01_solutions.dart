import 'package:material_ui/material_ui.dart';

// #docregion hello
/// Chapter 1's HelloPage with a name in the app bar and a message.
class MyHelloPage extends StatelessWidget {
  const MyHelloPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Asha Verma')),
      body: const Center(
        child: Text(
          'Learning Flutter, one widget at a time.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}
// #enddocregion hello
