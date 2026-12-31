import 'package:fcr_code/ch09/orders.dart';
import 'package:fcr_code/ch12/sales_chart.dart';
import 'package:fcr_code/solutions/ch13_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // #docregion colored-card-test
  testWidgets('the background color animates', (tester) async {
    final scheme = ThemeData().colorScheme;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ColoredExpandableOrderCard(order: sampleOrders.first),
        ),
      ),
    );
    Color background() {
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(AnimatedContainer),
              matching: find.byType(Container),
            )
            .first,
      );
      return (container.decoration! as BoxDecoration).color!;
    }

    expect(background(), scheme.surfaceContainerLow);
    await tester.tap(find.text('Order #${sampleOrders.first.id}'));
    await tester.pump(); // starts the animation
    await tester.pump(const Duration(milliseconds: 150)); // halfway
    expect(background(), isNot(scheme.surfaceContainerLow));
    expect(background(), isNot(scheme.secondaryContainer));
    await tester.pumpAndSettle();
    expect(background(), scheme.secondaryContainer);
  });
  // #enddocregion colored-card-test

  group('Exercise 13.3', () {
    Future<void> show(WidgetTester tester, {bool reduce = false}) =>
        tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduce),
              child: const Scaffold(body: ShakeDemoForm()),
            ),
          ),
        );

    double buttonX(WidgetTester tester) =>
        tester.getTopLeft(find.byType(FilledButton)).dx;

    // #docregion shake-test
    testWidgets('an invalid form shakes the button, which returns', (
      tester,
    ) async {
      await show(tester);
      final home = buttonX(tester);

      await tester.tap(find.text('Create account'));
      // Sample the position every 10 ms and count the turns.
      final positions = <double>[];
      for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        positions.add(buttonX(tester) - home);
      }
      await tester.pumpAndSettle();

      expect(positions.reduce((a, b) => a > b ? a : b), closeTo(10, 0.5));
      expect(positions.reduce((a, b) => a < b ? a : b), closeTo(-10, 0.5));
      // Count the moves to the left that turn into moves to the right.
      // A sample may land on a turn, so steps of zero are skipped.
      var leftTurns = 0;
      var lastStep = 0.0;
      for (var i = 1; i < positions.length; i++) {
        final step = positions[i] - positions[i - 1];
        if (step == 0) continue;
        if (lastStep < 0 && step > 0) leftTurns++;
        lastStep = step;
      }
      expect(leftTurns, 3);
      expect(buttonX(tester), home); // back in place
    });

    testWidgets('a valid form does not shake', (tester) async {
      await show(tester);
      final home = buttonX(tester);
      await tester.enterText(find.byType(TextFormField), 'Ada');
      await tester.tap(find.text('Create account'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(buttonX(tester), home);
    });
    // #enddocregion shake-test

    testWidgets('reduced motion: no shake', (tester) async {
      await show(tester, reduce: true);
      final home = buttonX(tester);
      await tester.tap(find.text('Create account'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(buttonX(tester), home);
      expect(find.text('Enter your name'), findsOneWidget);
    });
  });

  group('Exercise 13.5', () {
    Future<void> show(WidgetTester tester, {bool reduce = false}) =>
        tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduce),
              child: const Scaffold(
                body: Padding(
                  padding: EdgeInsets.all(16),
                  child: AnimatedSalesChart(),
                ),
              ),
            ),
          ),
        );

    List<double> heights(WidgetTester tester) {
      final paint = tester.widget<CustomPaint>(
        find.byKey(const ValueKey('bars')),
      );
      return (paint.painter! as AnimatedBarsPainter).fractions;
    }

    // The highest day of both weeks, which is the top of the chart.
    const top = 168300;
    final thisWeek = [for (final s in weekSales) s.cents / top];
    final lastWeek = [for (final s in lastWeekSales) s.cents / top];

    // #docregion chart-test
    testWidgets('the bars grow one after another', (tester) async {
      await show(tester);
      await tester.pump(const Duration(milliseconds: 500)); // halfway
      final half = heights(tester);
      expect(half.first, closeTo(thisWeek.first, 1e-9)); // done
      expect(half.last, 0); // not started
      for (var i = 1; i < half.length - 1; i++) {
        // Every bar in between is on its way.
        expect(half[i], inExclusiveRange(0, thisWeek[i]));
      }
      await tester.pumpAndSettle();
      expect(heights(tester), thisWeek);
    });

    testWidgets('switching weeks moves each bar to its new height', (
      tester,
    ) async {
      await show(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Last week'));
      await tester.pump(); // starts the animation
      await tester.pump(const Duration(milliseconds: 500));
      final half = heights(tester);
      for (var i = 0; i < half.length; i++) {
        // easeInOutCubic is symmetric, so about halfway at t = 0.5.
        expect(half[i], closeTo((thisWeek[i] + lastWeek[i]) / 2, 0.005));
      }
      await tester.pumpAndSettle();
      expect(heights(tester), lastWeek);
    });

    testWidgets('reduced motion shows the final heights at once', (
      tester,
    ) async {
      await show(tester, reduce: true);
      expect(heights(tester), thisWeek);
      await tester.tap(find.text('Last week'));
      await tester.pump();
      expect(heights(tester), lastWeek);
    });
    // #enddocregion chart-test
  });
}
