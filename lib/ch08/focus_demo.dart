import 'package:material_ui/material_ui.dart';

/// Moving focus between fields, requesting focus from code and dismissing
/// the keyboard.
class FocusDemo extends StatefulWidget {
  const FocusDemo({super.key});

  @override
  State<FocusDemo> createState() => _FocusDemoState();
}

class _FocusDemoState extends State<FocusDemo> {
  // #docregion focus
  final _promoFocus = FocusNode();

  @override
  void dispose() {
    _promoFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Focus')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const TextField(
              // "Next" moves focus to the following field automatically.
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            TextField(
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'City'),
              // Dismiss the keyboard when the user taps elsewhere.
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
            TextField(
              focusNode: _promoFocus,
              decoration: const InputDecoration(labelText: 'Promo code'),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _promoFocus.requestFocus,
              child: const Text('I have a promo code'),
            ),
          ],
        ),
      ),
    );
  }

  // #enddocregion focus
}
