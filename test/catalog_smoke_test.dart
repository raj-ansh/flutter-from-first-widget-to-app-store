// Builds every example screen listed in lib/catalog.dart and checks
// that no exception is thrown during the first frames.
import 'package:fcr_code/catalog.dart';
import 'package:fcr_code/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('example browser lists examples', (tester) async {
    await tester.pumpWidget(const ExampleBrowserApp());
    expect(find.text('Book examples'), findsOneWidget);
  });

  for (final example in examples.where((e) => e.smokeTest)) {
    testWidgets('Ch ${example.chapter}: ${example.title} builds', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: Builder(builder: example.builder)),
      );
      // Long enough for short startup work, such as simulated loading.
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }
}
