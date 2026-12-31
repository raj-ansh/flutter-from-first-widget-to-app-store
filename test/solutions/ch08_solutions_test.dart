import 'package:fcr_code/solutions/ch08_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the counter turns red above 20 characters', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DisplayNameField())),
    );
    final error = Theme.of(tester.element(find.byType(TextField)))
        .colorScheme
        .error;
    Color? counterColor() =>
        tester.widget<Text>(find.textContaining('/20')).style?.color;

    await tester.enterText(find.byType(TextField), 'A' * 20);
    await tester.pump();
    expect(find.text('20/20'), findsOneWidget);
    expect(counterColor(), isNot(error));

    await tester.enterText(find.byType(TextField), 'A' * 21);
    await tester.pump();
    expect(find.text('21/20'), findsOneWidget);
    expect(counterColor(), error);
  });

  // #docregion phone-test
  group('PhoneNumberFormatter', () {
    final formatter = PhoneNumberFormatter();

    /// Applies an edit: [text] with the cursor at [cursor] (the end when
    /// omitted), after [before].
    TextEditingValue edit(
      TextEditingValue before,
      String text, [
      int? cursor,
    ]) => formatter.formatEditUpdate(
      before,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: cursor ?? text.length),
      ),
    );

    test('typing one digit at a time', () {
      var value = TextEditingValue.empty;
      for (final digit in '5551234567'.split('')) {
        value = edit(value, value.text + digit);
      }
      expect(value.text, '(555) 123-4567');
      expect(value.selection.end, value.text.length);
    });

    test('an eleventh digit is ignored', () {
      final full = edit(TextEditingValue.empty, '5551234567');
      expect(edit(full, '${full.text}8').text, '(555) 123-4567');
    });

    test('pasting any punctuation', () {
      expect(
        edit(TextEditingValue.empty, '555.123.4567').text,
        '(555) 123-4567',
      );
    });

    test('backspace at the end removes the last digit', () {
      final full = edit(TextEditingValue.empty, '5551234567');
      final shorter = edit(full, '(555) 123-456');
      expect(shorter.text, '(555) 123-456');
    });

    test('backspace over ") " removes the digit before it', () {
      final value = edit(TextEditingValue.empty, '55512');
      expect(value.text, '(555) 12');
      // The cursor was after the space; backspace deleted the space.
      final after = edit(value, '(555)12', 5);
      expect(after.text, '(551) 2');
      expect(after.selection.end, 3); // after "(55", where the 5 was
    });

    test('typing in the middle keeps the cursor after the new digit', () {
      final value = edit(TextEditingValue.empty, '5551234567');
      // Insert 9 after "(555) 1": the cursor was at 7, now at 8.
      final after = edit(value, '(555) 19234-567', 8);
      expect(after.text, '(555) 192-3456');
      expect(after.selection.end, 8);
    });
  });
  // #enddocregion phone-test

  // #docregion form-test
  group('AddressForm', () {
    Future<List<bool>> pumpForm(WidgetTester tester) async {
      final submitted = <bool>[];
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AddressForm(onValid: () => submitted.add(true))),
        ),
      );
      return submitted;
    }

    Future<void> fillShipping(WidgetTester tester) async {
      for (final (label, text) in [
        ('Street', '1 Main St'),
        ('City', 'Springfield'),
        ('Postal code', '12345'),
        ('Country', 'US'),
      ]) {
        await tester.enterText(find.widgetWithText(TextFormField, label), text);
      }
    }

    testWidgets('with the switch on, only shipping is validated', (
      tester,
    ) async {
      final submitted = await pumpForm(tester);
      await fillShipping(tester);
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(find.text('Billing address'), findsNothing);
      expect(submitted, [true]);
    });

    testWidgets('with the switch off, billing must be filled in too', (
      tester,
    ) async {
      final submitted = await pumpForm(tester);
      await fillShipping(tester);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(find.text('Billing address'), findsOneWidget);
      expect(find.text('Street is required'), findsOneWidget);
      expect(submitted, isEmpty);
    });
  });
  // #enddocregion form-test
}
