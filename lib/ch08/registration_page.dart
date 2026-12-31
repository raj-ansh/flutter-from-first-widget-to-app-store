import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'checkbox_form_field.dart';
import 'selection_controls_demo.dart' show countries;
import 'validators.dart';

/// The data collected by the registration form.
class Registration {
  const Registration({
    required this.name,
    required this.email,
    required this.phone,
    required this.country,
    required this.birthDate,
    required this.newsletter,
  });

  final String name;
  final String email;
  final String? phone;
  final String country;
  final DateTime birthDate;
  final bool newsletter;
}

/// Sends a registration to a server. Throws when registration fails.
typedef RegisterCallback = Future<void> Function(Registration registration);

/// A complete registration form with validation, a date picker, a dropdown,
/// a custom form field, a busy state and protection against losing input.
class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key, this.onRegister, this.today});

  /// Called with valid data. Defaults to a short simulated network call.
  final RegisterCallback? onRegister;

  /// "Today" for the age check; tests pass a fixed date.
  final DateTime? today;

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  // #docregion state
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _birthDateText = TextEditingController();
  DateTime? _birthDate;
  String? _country;
  bool _newsletter = false;
  bool _submitting = false;
  bool _dirty = false; // true once the user has typed something

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _birthDateText]) {
      c.dispose();
    }
    super.dispose();
  }
  // #enddocregion state

  DateTime get _today => widget.today ?? DateTime.now();

  // #docregion birthdate
  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      helpText: 'Date of birth',
      initialDate: _birthDate ?? DateTime(_today.year - 25),
      firstDate: DateTime(1900),
      lastDate: _today,
      initialDatePickerMode: DatePickerMode.year, // pick the year first
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = picked;
      _birthDateText.text = MaterialLocalizations.of(context)
          .formatShortDate(picked); // includes the year
    });
  }
  // #enddocregion birthdate

  // #docregion submit
  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.validate()) return; // shows every error message at once

    final registration = Registration(
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      country: _country!,
      birthDate: _birthDate!,
      newsletter: _newsletter,
    );
    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await (widget.onRegister ?? _fakeRegister)(registration);
      _dirty = false;
      messenger.showSnackBar(
        SnackBar(content: Text('Welcome, ${registration.name}!')),
      );
    } on Exception catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not create your account: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
  // #enddocregion submit

  static Future<void> _fakeRegister(Registration registration) =>
      Future.delayed(const Duration(seconds: 1));

  // #docregion leave
  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard your changes?'),
        content: const Text('The information you entered will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if ((leave ?? false) && mounted) Navigator.pop(context);
  }
  // #enddocregion leave

  @override
  Widget build(BuildContext context) {
    // #docregion popscope
    return PopScope<Object?>(
      canPop: !_dirty, // block the back button while there is unsaved input
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Create account')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUnfocus,
          onChanged: () {
            if (!_dirty) setState(() => _dirty = true);
          },
          // #enddocregion popscope
          // #docregion layout
          child: Theme(
            // One outlined style for every field, including the dropdown.
            data: Theme.of(context).copyWith(
              inputDecorationTheme: const InputDecorationThemeData(
                border: OutlineInputBorder(),
              ),
            ),
            // A Column in a scroll view, not a ListView: a lazy list builds
            // only the visible fields, and validate() skips the others.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    // #enddocregion layout
                    // #docregion fields
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: 'Full name'),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      validator: Validators.notEmpty('Name'),
                    ),
                    TextFormField(
                      controller: _email,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: Validators.email,
                    ),
                    TextFormField(
                      controller: _phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone (optional)',
                      ),
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9 +()-]'),
                        ),
                      ],
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      validator: Validators.phone,
                    ),
                    // #enddocregion fields
                    // #docregion country
                    DropdownMenuFormField<String>(
                      label: const Text('Country'),
                      expandedInsets: EdgeInsets.zero,
                      enableFilter: true,
                      requestFocusOnTap: true,
                      dropdownMenuEntries: [
                        for (final country in countries)
                          DropdownMenuEntry(value: country, label: country),
                      ],
                      onSelected: (value) => _country = value,
                      validator: (value) =>
                          value == null ? 'Choose your country' : null,
                    ),
                    // #enddocregion country
                    // #docregion birthdate-field
                    TextFormField(
                      controller: _birthDateText,
                      readOnly: true, // the picker, not the keyboard, sets it
                      onTap: _pickBirthDate,
                      decoration: const InputDecoration(
                        labelText: 'Date of birth',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      validator: (_) => Validators.adult(_birthDate, _today),
                    ),
                    // #enddocregion birthdate-field
                    // #docregion passwords
                    TextFormField(
                      controller: _password,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        helperText:
                            'At least 8 characters, letters and numbers',
                      ),
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: Validators.password,
                    ),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Confirm password',
                      ),
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: Validators.matches(
                        () => _password.text,
                        'Passwords do not match',
                      ),
                    ),
                    // #enddocregion passwords
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Send me product news'),
                      value: _newsletter,
                      onChanged: (value) => setState(() => _newsletter = value),
                    ),
                    // #docregion terms
                    CheckboxFormField(
                      title: const Text('I accept the terms of service'),
                      validator: (accepted) => accepted ?? false
                          ? null
                          : 'You must accept the terms to continue',
                    ),
                    // #enddocregion terms
                    // #docregion button
                    FilledButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Create account'),
                    ),
                    // #enddocregion button
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
