import 'package:fcr_code/ch08/focus_demo.dart';
import 'package:fcr_code/ch08/formatters.dart';
import 'package:fcr_code/ch08/pickers_demo.dart';
import 'package:fcr_code/ch08/registration_page.dart';
import 'package:fcr_code/ch08/selection_controls_demo.dart';
import 'package:fcr_code/ch08/validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

TextEditingValue typed(String text) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: text.length),
);

void main() {
  // #docregion validator-tests
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('asha@'), 'Enter a valid email address');
      expect(Validators.email(' asha@example.com '), isNull);
    });

    test('password needs 8 characters with letters and numbers', () {
      expect(Validators.password('abc1'), 'Use at least 8 characters');
      expect(Validators.password('abcdefgh'), 'Use both letters and numbers');
      expect(Validators.password('abcdefg1'), isNull);
    });

    test('adult counts birthdays correctly', () {
      final today = DateTime(2026, 6, 15);
      expect(Validators.adult(DateTime(2008, 6, 15), today), isNull);
      expect(
        Validators.adult(DateTime(2008, 6, 16), today),
        'You must be at least 18 years old',
      );
    });
  });
  // #enddocregion validator-tests

  test('phone is optional but must have 7 to 15 digits', () {
    expect(Validators.phone(''), isNull);
    expect(Validators.phone('+91 98765 43210'), isNull);
    expect(Validators.phone('12 34'), contains('7 to 15 digits'));
  });

  // #docregion formatter-tests
  group('GroupedDigitsFormatter', () {
    final formatter = GroupedDigitsFormatter();

    test('groups digits in fours and moves the cursor', () {
      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        typed('12345'),
      );
      expect(result.text, '1234 5');
      expect(result.selection.baseOffset, 6);
    });

    test('drops other characters and limits the length', () {
      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        typed('ab 1234-5678-9012-3456-7890'),
      );
      expect(result.text, '1234 5678 9012 3456');
    });
  });
  // #enddocregion formatter-tests

  test('UpperCaseFormatter', () {
    final result = UpperCaseFormatter().formatEditUpdate(
      TextEditingValue.empty,
      typed('save10'),
    );
    expect(result.text, 'SAVE10');
  });

  testWidgets('formatters run on typed text', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FormattersDemo()));
    await tester.enterText(find.byType(TextField).first, '12ab3456789');
    expect(find.text('123456'), findsOneWidget);
  });

  testWidgets('the Next action moves focus to the following field', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: FocusDemo()));
    await tester.tap(find.widgetWithText(TextField, 'Name'));
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    final city = tester.widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextField, 'City'),
        matching: find.byType(EditableText),
      ),
    );
    expect(city.focusNode.hasFocus, isTrue);
  });

  testWidgets('selection controls update their values', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SelectionControlsDemo()));
    await tester.tap(find.text('Express (next day)'));
    await tester.tap(find.text('Send me the newsletter'));
    await tester.pump();
    final summary = tester.widget<Text>(find.byKey(const Key('summary')));
    expect(summary.data, contains('delivery: express'));
    expect(summary.data, contains('Newsletter: true'));
  });

  testWidgets('the date picker returns the chosen date', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PickersDemo()));
    await tester.tap(find.text('Delivery date'));
    await tester.pumpAndSettle();
    expect(find.text('Select delivery date'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('No date selected'), findsNothing);
  });

  group('RegistrationPage', () {
    final today = DateTime(2026, 6, 15);

    // A tall window, so that the lazily built ListView builds every field.
    setUp(() {
      final view =
          TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(800, 2000);
      view.devicePixelRatio = 1;
      addTearDown(view.reset);
    });

    Future<void> fillValidForm(WidgetTester tester) async {
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Asha Verma',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'asha@example.com',
      );
      await tester.tap(
        find.widgetWithText(DropdownMenuFormField<String>, 'Country'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('India').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextFormField, 'Date of birth'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK')); // accept the initial date
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'flutter26',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'flutter26',
      );
      await tester.tap(find.text('I accept the terms of service'));
      await tester.pump();
    }

    Future<void> tapSubmit(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pump();
    }

    // #docregion form-tests
    testWidgets('submitting an empty form shows the errors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: RegistrationPage(today: today)),
      );
      await tapSubmit(tester);
      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Choose your country'), findsOneWidget);
    });

    testWidgets('a valid form is sent to onRegister', (tester) async {
      Registration? sent;
      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationPage(
            today: today,
            onRegister: (registration) async => sent = registration,
          ),
        ),
      );
      await fillValidForm(tester);
      await tapSubmit(tester);
      await tester.pumpAndSettle();
      expect(sent?.email, 'asha@example.com');
      expect(sent?.country, 'India');
      expect(sent?.birthDate, DateTime(2001));
      expect(find.text('Welcome, Asha Verma!'), findsOneWidget);
    });
    // #enddocregion form-tests

    testWidgets('mismatched passwords are reported', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: RegistrationPage(today: today)),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'flutter26',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'flutter62',
      );
      await tapSubmit(tester);
      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('a failed registration shows an error message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationPage(
            today: today,
            onRegister: (_) async => throw Exception('email already in use'),
          ),
        ),
      );
      await fillValidForm(tester);
      await tapSubmit(tester);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Could not create your account: Exception: email already in use',
        ),
        findsOneWidget,
      );
    });

    testWidgets('leaving with unsaved input asks for confirmation', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => RegistrationPage(today: today),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Asha',
      );
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard your changes?'), findsOneWidget);

      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget); // back on the first page
    });
  });
}
