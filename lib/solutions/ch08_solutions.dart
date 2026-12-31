import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ch08/validators.dart';

// #docregion counter
/// A name field with a counter that turns red above [limit] characters.
/// Unlike maxLength, it lets the user type on and fix the name later.
class DisplayNameField extends StatefulWidget {
  const DisplayNameField({super.key, this.limit = 20});

  final int limit;

  @override
  State<DisplayNameField> createState() => _DisplayNameFieldState();
}

class _DisplayNameFieldState extends State<DisplayNameField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds only the field when the text changes.
    return ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, value, _) {
        final length = value.text.characters.length; // emoji count as 1
        final tooLong = length > widget.limit;
        return TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: 'Display name',
            counter: Text(
              '$length/${widget.limit}',
              style: TextStyle(
                color: tooLong ? Theme.of(context).colorScheme.error : null,
              ),
            ),
          ),
        );
      },
    );
  }
}
// #enddocregion counter

// #docregion phone
/// Formats up to ten digits as (555) 123-4567 while the user types.
class PhoneNumberFormatter extends TextInputFormatter {
  static final _nonDigit = RegExp(r'\D');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(_nonDigit, '');
    var cursor = newValue.selection.isValid
        ? newValue.selection.end
        : newValue.text.length;
    var digitsBefore = _digitCount(newValue.text.substring(0, cursor));

    // Backspace over "(", ")", " " or "-" removes no digit, and the
    // formatting would put the character straight back: the key would
    // seem broken. Remove the digit before it instead.
    final oldDigits = oldValue.text.replaceAll(_nonDigit, '');
    final deletedOnlyFormatting =
        newValue.text.length < oldValue.text.length && digits == oldDigits;
    if (deletedOnlyFormatting && digitsBefore > 0) {
      digits = digits.replaceRange(digitsBefore - 1, digitsBefore, '');
      digitsBefore--;
    }

    if (digits.length > 10) digits = digits.substring(0, 10);
    digitsBefore = digitsBefore.clamp(0, digits.length);
    final text = _format(digits);

    // Put the cursor after the same number of digits as before.
    cursor = 0;
    for (var seen = 0; cursor < text.length && seen < digitsBefore; cursor++) {
      if (_isDigit(text[cursor])) seen++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }

  static String _format(String d) => switch (d.length) {
    0 => '',
    <= 3 => '($d',
    <= 6 => '(${d.substring(0, 3)}) ${d.substring(3)}',
    _ => '(${d.substring(0, 3)}) ${d.substring(3, 6)}-${d.substring(6)}',
  };

  static int _digitCount(String s) => s.replaceAll(_nonDigit, '').length;
  static bool _isDigit(String c) => !_nonDigit.hasMatch(c);
}
// #enddocregion phone

// #docregion address
/// The controllers of one address. The form's State owns and disposes
/// them, so the text survives when a section is hidden and shown again.
class AddressControllers {
  final street = TextEditingController();
  final city = TextEditingController();
  final postalCode = TextEditingController();
  final country = TextEditingController();

  void dispose() {
    for (final c in [street, city, postalCode, country]) {
      c.dispose();
    }
  }
}

class AddressFields extends StatelessWidget {
  const AddressFields({
    super.key,
    required this.title,
    required this.controllers,
  });

  final String title;
  final AddressControllers controllers;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      TextFormField(
        controller: controllers.street,
        decoration: const InputDecoration(labelText: 'Street'),
        validator: Validators.notEmpty('Street'),
      ),
      TextFormField(
        controller: controllers.city,
        decoration: const InputDecoration(labelText: 'City'),
        validator: Validators.notEmpty('City'),
      ),
      TextFormField(
        controller: controllers.postalCode,
        decoration: const InputDecoration(labelText: 'Postal code'),
        validator: Validators.notEmpty('Postal code'),
      ),
      TextFormField(
        controller: controllers.country,
        decoration: const InputDecoration(labelText: 'Country'),
        validator: Validators.notEmpty('Country'),
      ),
    ],
  );
}
// #enddocregion address

// #docregion form
class AddressForm extends StatefulWidget {
  const AddressForm({super.key, required this.onValid});

  final VoidCallback onValid;

  @override
  State<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<AddressForm> {
  final _formKey = GlobalKey<FormState>();
  final _shipping = AddressControllers();
  final _billing = AddressControllers();
  bool _billingSame = true;

  @override
  void dispose() {
    _shipping.dispose();
    _billing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AddressFields(title: 'Shipping address', controllers: _shipping),
        SwitchListTile(
          title: const Text('Billing address is the same'),
          value: _billingSame,
          onChanged: (value) => setState(() => _billingSame = value),
        ),
        // A field that is not in the tree is not part of the Form, so a
        // hidden section is not validated.
        if (!_billingSame)
          AddressFields(title: 'Billing address', controllers: _billing),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) widget.onValid();
          },
          child: const Text('Continue'),
        ),
      ],
    ),
  );
}
// #enddocregion form
