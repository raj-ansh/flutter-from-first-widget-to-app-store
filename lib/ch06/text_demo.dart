import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: TextDemo()));

class TextDemo extends StatelessWidget {
  const TextDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Text')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // #docregion basic
          const Text('Plain text uses the default text style.'),
          Text('Headline from the theme', style: textTheme.headlineSmall),
          const Text(
            'Custom style',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              letterSpacing: 1.2,
              color: Colors.teal,
              decoration: TextDecoration.underline,
            ),
          ),
          // #enddocregion basic
          const SizedBox(height: 16),
          // #docregion overflow
          const SizedBox(
            width: 220,
            child: Text(
              'A very long product description that will not fit on one line',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Text(
            'Centered, at most two lines, and allowed to wrap onto the '
            'second line when the space runs out.',
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
          // #enddocregion overflow
          const SizedBox(height: 16),
          // #docregion rich
          Text.rich(
            TextSpan(
              text: 'By continuing you accept our ',
              children: [
                TextSpan(
                  text: 'Terms of Service',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () => debugPrint('Open terms'),
                ),
                const TextSpan(text: ' and '),
                const TextSpan(
                  text: 'Privacy Policy',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
          // #enddocregion rich
          const SizedBox(height: 16),
          // #docregion default-style
          DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.deepPurple, fontSize: 18),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Inherits purple 18 pt'),
                Text('So does this one'),
                Text('This one overrides', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          // #enddocregion default-style
          const SizedBox(height: 16),
          // #docregion selectable
          const SelectableText('Order ID: 8F3K-22Q1 (long-press to copy)'),
          // #enddocregion selectable
        ],
      ),
    );
  }
}
