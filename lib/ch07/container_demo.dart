import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: ContainerDemo()));

class ContainerDemo extends StatelessWidget {
  const ContainerDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Container')),
      body: Center(
        // #docregion container
        child: Container(
          width: 280,
          margin: const EdgeInsets.all(16), // space outside the decoration
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.indigo.shade200),
            boxShadow: const [
              BoxShadow(
                blurRadius: 12,
                offset: Offset(0, 4),
                color: Color(0x22000000),
              ),
            ],
            gradient: LinearGradient(
              colors: [Colors.indigo.shade50, Colors.white],
            ),
          ),
          child: const Text(
            'Container combines size, padding, margin, '
            'alignment and decoration in one widget.',
          ),
        ),
        // #enddocregion container
      ),
    );
  }
}
