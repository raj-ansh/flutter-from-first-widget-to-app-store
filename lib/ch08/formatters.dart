import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

// #docregion upper
/// Converts everything the user types to upper case.
class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Same length, so the selection stays valid.
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
// #enddocregion upper

// #docregion grouped
/// Keeps only digits and groups them, for example `1234 5678 9012`.
class GroupedDigitsFormatter extends TextInputFormatter {
  GroupedDigitsFormatter({this.groupSize = 4, this.maxDigits = 16});

  final int groupSize;
  final int maxDigits;

  static final _nonDigit = RegExp(r'\D');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(_nonDigit, '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % groupSize == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }

    // Put the cursor after the same number of digits as before formatting.
    final cursor = newValue.selection.isValid
        ? newValue.selection.end
        : newValue.text.length;
    final digitsBefore = newValue.text
        .substring(0, cursor)
        .replaceAll(_nonDigit, '')
        .length
        .clamp(0, digits.length);
    final spacesBefore = digitsBefore == 0
        ? 0
        : (digitsBefore - 1) ~/ groupSize;

    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: digitsBefore + spacesBefore),
    );
  }
}
// #enddocregion grouped

/// Shows built-in and custom input formatters.
class FormattersDemo extends StatelessWidget {
  const FormattersDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input formatters')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // #docregion usage
          TextField(
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: const InputDecoration(labelText: 'PIN code (6 digits)'),
          ),
          TextField(
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
              UpperCaseFormatter(),
            ],
            decoration: const InputDecoration(labelText: 'Promo code'),
          ),
          TextField(
            keyboardType: TextInputType.number,
            inputFormatters: [GroupedDigitsFormatter()],
            decoration: const InputDecoration(
              labelText: 'Gift card number',
              hintText: '1234 5678 9012 3456',
            ),
          ),
          // #enddocregion usage
        ],
      ),
    );
  }
}
