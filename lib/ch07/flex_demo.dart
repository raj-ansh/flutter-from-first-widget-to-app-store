import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: FlexDemo()));

class FlexDemo extends StatelessWidget {
  const FlexDemo({super.key});

  @override
  Widget build(BuildContext context) {
    Widget box(String label, Color color, {double width = 60}) => Container(
      width: width,
      height: 40,
      color: color,
      alignment: Alignment.center,
      child: Text(label, style: const TextStyle(color: Colors.white)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Row, Column and Flex')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // #docregion row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              box('A', Colors.red),
              box('B', Colors.green),
              box('C', Colors.blue),
            ],
          ),
          // #enddocregion row
          const SizedBox(height: 16),
          // #docregion expanded
          Row(
            children: [
              box('fixed', Colors.grey, width: 70),
              Expanded(child: box('flex 1', Colors.orange)),
              Expanded(flex: 2, child: box('flex 2', Colors.purple)),
            ],
          ),
          // #enddocregion expanded
          const SizedBox(height: 16),
          // #docregion flexible
          Row(
            children: [
              // Flexible lets the child be smaller than its share.
              Flexible(child: box('Flexible', Colors.teal, width: 90)),
              const Spacer(), // an empty Expanded
              box('end', Colors.brown),
            ],
          ),
          // #enddocregion flexible
          const SizedBox(height: 16),
          // #docregion column
          Container(
            color: Colors.grey.shade200,
            child: Column(
              mainAxisSize: MainAxisSize.min, // as short as the children
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                box('stretched', Colors.indigo),
                const SizedBox(height: 8),
                box('stretched too', Colors.indigo.shade300),
              ],
            ),
          ),
          // #enddocregion column
          const SizedBox(height: 16),
          // #docregion spacing
          Row(
            spacing: 12, // gap between children
            children: [
              box('1', Colors.cyan),
              box('2', Colors.cyan),
              box('3', Colors.cyan),
            ],
          ),
          // #enddocregion spacing
        ],
      ),
    );
  }
}
