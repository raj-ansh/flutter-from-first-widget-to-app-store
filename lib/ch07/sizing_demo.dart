import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: SizingDemo()));

/// A labeled, colored box used to visualize sizes.
class Swatch extends StatelessWidget {
  const Swatch(this.label, {super.key, this.color = Colors.teal});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Center(
        child: Text(label, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}

class SizingDemo extends StatelessWidget {
  const SizingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sizing and alignment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // #docregion align
          Container(
            height: 120,
            color: Colors.grey.shade300,
            child: const Align(
              alignment: Alignment.bottomRight, // (1, 1)
              child: SizedBox(width: 80, height: 40, child: Swatch('80×40')),
            ),
          ),
          // #enddocregion align
          const SizedBox(height: 16),
          // #docregion sized
          // A tight constraint: exactly 200 × 60.
          const SizedBox(width: 200, height: 60, child: Swatch('200×60')),
          const SizedBox(height: 8),
          // Minimum and maximum sizes.
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, maxWidth: 240),
            child: const Swatch('at least 48 tall, at most 240 wide'),
          ),
          // #enddocregion sized
          const SizedBox(height: 16),
          // #docregion fitted
          Container(
            width: 160,
            height: 50,
            color: Colors.grey.shade300,
            // Scales the text down so it fits instead of overflowing.
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('A long headline that needs to shrink'),
            ),
          ),
          // #enddocregion fitted
          const SizedBox(height: 16),
          // #docregion aspect
          const AspectRatio(aspectRatio: 16 / 9, child: Swatch('16:9 video')),
          // #enddocregion aspect
          const SizedBox(height: 16),
          // #docregion transform
          Row(
            children: [
              const RotatedBox(quarterTurns: 1, child: Text('Rotated')),
              const SizedBox(width: 24),
              Transform.rotate(
                angle: -0.2, // radians
                child: const Chip(label: Text('Tilted')),
              ),
              const SizedBox(width: 24),
              Transform.scale(scale: 1.4, child: const Icon(Icons.star)),
            ],
          ),
          // #enddocregion transform
        ],
      ),
    );
  }
}
