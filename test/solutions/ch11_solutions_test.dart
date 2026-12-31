import 'dart:math';

import 'package:fcr_code/ch09/orders.dart';
import 'package:fcr_code/ch11/app_theme.dart';
import 'package:fcr_code/solutions/ch11_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  // #docregion variants-test
  test('fidelity keeps the hue and strength of the seed', () {
    final seed = HSLColor.fromColor(orangeSeed);
    HSLColor primary(DynamicSchemeVariant v) =>
        HSLColor.fromColor(schemeFor(v).primary);

    final tonalSpot = primary(DynamicSchemeVariant.tonalSpot);
    final fidelity = primary(DynamicSchemeVariant.fidelity);
    final vibrant = primary(DynamicSchemeVariant.vibrant);

    // No variant returns the seed itself: primary must be dark enough
    // for white text on it.
    expect(schemeFor(DynamicSchemeVariant.fidelity).primary, isNot(orangeSeed));
    // tonalSpot, the default, turns the orange into a muted brown.
    expect((fidelity.hue - seed.hue).abs(), lessThan(3));
    expect((tonalSpot.hue - seed.hue).abs(), greaterThan(3));
    expect(tonalSpot.saturation, lessThan(0.5));
    // fidelity and vibrant keep the saturation of a strong seed.
    expect(fidelity.saturation, greaterThan(0.9));
    expect(vibrant.saturation, greaterThan(0.9));
  });
  // #enddocregion variants-test

  // #docregion contrast-test
  test('every status, canceled included, has readable text', () {
    for (final brightness in Brightness.values) {
      final colors = TrackedStatusColors.forBrightness(brightness);
      for (final status in TrackedStatus.values) {
        final style = colors.forStatus(status);
        expect(
          contrast(style.background, style.foreground),
          greaterThanOrEqualTo(4.5),
          reason: '$brightness ${status.name}',
        );
      }
    }
  });
  // #enddocregion contrast-test

  group('Exercise 11.5', () {
    Future<void> show(
      WidgetTester tester,
      double width, {
      double textScale = 1,
    }) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const Scaffold(body: AdaptiveDashboard(orders: sampleOrders)),
        ),
      );
    }

    Offset cardAt(WidgetTester tester, String status) =>
        tester.getTopLeft(find.byKey(ValueKey('card-$status')));

    // #docregion layout-test
    testWidgets('compact: one column', (tester) async {
      await show(tester, 400);
      final open = cardAt(tester, 'open');
      final shipped = cardAt(tester, 'shipped');
      expect(shipped.dx, open.dx);
      expect(shipped.dy, greaterThan(open.dy));
      expect(find.text('Total revenue'), findsNothing);
    });

    testWidgets('medium: three cards in a row', (tester) async {
      await show(tester, 700);
      final open = cardAt(tester, 'open');
      final delivered = cardAt(tester, 'delivered');
      expect(delivered.dy, open.dy);
      expect(delivered.dx, greaterThan(open.dx));
      expect(find.text('Total revenue'), findsNothing);
    });

    testWidgets('medium: large text makes the cards taller', (tester) async {
      await show(tester, 700, textScale: 2);
      expect(tester.takeException(), isNull); // no overflow
      expect(cardAt(tester, 'delivered').dy, cardAt(tester, 'open').dy);
    });

    testWidgets('large: the revenue summary above the grid', (tester) async {
      await show(tester, 1300);
      final total = sampleOrders.fold(0, (sum, o) => sum + o.totalCents);
      expect(find.text(money(total)), findsOneWidget);
      expect(
        tester.getBottomLeft(find.text('Total revenue')).dy,
        lessThan(cardAt(tester, 'open').dy),
      );
    });
    // #enddocregion layout-test
  });
}
