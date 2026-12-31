import 'package:fcr_code/solutions/ch01_solutions.dart';
import 'package:fcr_code/solutions/ch06_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Chapter 1: the page shows a name and a message', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MyHelloPage()));
    expect(find.text('Asha Verma'), findsOneWidget);
    expect(find.textContaining('one widget at a time'), findsOneWidget);
  });

  testWidgets('Chapter 6: three badges', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InfoBadges()));
    expect(find.byType(InfoBadge), findsNWidgets(3));
    expect(find.byIcon(Icons.eco), findsOneWidget);
  });

  // #docregion countdown-test
  testWidgets('the countdown restarts when the parent changes it', (
    tester,
  ) async {
    var finished = 0;
    Widget timer(int seconds) => MaterialApp(
      home: CountdownTimer(seconds: seconds, onFinished: () => finished++),
    );

    await tester.pumpWidget(timer(3));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('1 s'), findsOneWidget);

    await tester.pumpWidget(timer(5)); // didUpdateWidget
    expect(find.text('5 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('0 s'), findsOneWidget);
    expect(finished, 1);

    await tester.pumpWidget(const SizedBox()); // dispose
    await tester.pump(const Duration(seconds: 5)); // no setState errors
  });
  // #enddocregion countdown-test

  testWidgets('prices follow the locale, and a change rebuilds', (
    tester,
  ) async {
    Widget app(String locale, String symbol) => MaterialApp(
      home: LocaleAppConfig(
        currencySymbol: symbol,
        showPricesWithTax: false,
        locale: locale,
        child: const LocalePriceLabel(3),
      ),
    );

    await tester.pumpWidget(app('en_US', r'$'));
    expect(find.text(r'$3.00'), findsOneWidget);

    await tester.pumpWidget(app('en_US', '€'));
    expect(find.text('€3.00'), findsOneWidget);

    // Only the locale changes: updateShouldNotify must compare it.
    await tester.pumpWidget(app('de_DE', '€'));
    expect(find.text('3,00 €'), findsOneWidget);
  });
}
