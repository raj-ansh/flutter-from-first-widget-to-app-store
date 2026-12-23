/// A validator returns an error message, or null when the value is valid:
/// the contract that [FormField.validator] expects.
typedef Validator<T> = String? Function(T? value);

// #docregion validators
/// Validation rules for the registration form. They are plain functions,
/// so they can be unit tested without building any widgets.
abstract final class Validators {
  static Validator<String> notEmpty(String field) =>
      (value) =>
          (value == null || value.trim().isEmpty) ? '$field is required' : null;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  /// Optional field: empty is fine, but a value must have 7 to 15 digits.
  static String? phone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a phone number with 7 to 15 digits';
    }
    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.length < 8) return 'Use at least 8 characters';
    if (!password.contains(RegExp('[A-Za-z]')) ||
        !password.contains(RegExp('[0-9]'))) {
      return 'Use both letters and numbers';
    }
    return null;
  }

  /// Valid when the value equals the current value of another field.
  static Validator<String> matches(String Function() other, String message) =>
      (value) => value == other() ? null : message;

  /// Valid when [birthDate] is at least [minAge] years before [today].
  static String? adult(DateTime? birthDate, DateTime today, {int minAge = 18}) {
    if (birthDate == null) return 'Date of birth is required';
    var age = today.year - birthDate.year;
    final hadBirthday =
        today.month > birthDate.month ||
        (today.month == birthDate.month && today.day >= birthDate.day);
    if (!hadBirthday) age--;
    return age >= minAge ? null : 'You must be at least $minAge years old';
  }
}
// #enddocregion validators
