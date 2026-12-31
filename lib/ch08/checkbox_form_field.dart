import 'package:material_ui/material_ui.dart';

// #docregion field
/// A checkbox that takes part in [Form] validation, saving and resetting.
class CheckboxFormField extends FormField<bool> {
  CheckboxFormField({
    super.key,
    required Widget title,
    super.validator,
    super.onSaved,
    super.initialValue = false,
  }) : super(
         builder: (field) {
           final theme = Theme.of(field.context);
           return CheckboxListTile(
             value: field.value ?? false,
             onChanged: field.didChange, // updates the value and rebuilds
             title: title,
             controlAffinity: ListTileControlAffinity.leading,
             contentPadding: EdgeInsets.zero,
             subtitle: field.hasError
                 ? Text(
                     field.errorText!,
                     style: TextStyle(color: theme.colorScheme.error),
                   )
                 : null,
           );
         },
       );
}
// #enddocregion field
