@Tags(['golden'])
library;

import 'package:fcr_code/ch09/orders.dart';
import 'package:fcr_code/ch11/app_theme.dart';
import 'package:fcr_code/solutions/ch11_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// #docregion dashboard-golden
// Exercise 11.5: the large layout, in both themes.
void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('dashboard, $name theme', (tester) async {
      tester.view.physicalSize = const Size(1300, 420);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const Scaffold(body: AdaptiveDashboard(orders: sampleOrders)),
        ),
      );
      await expectLater(
        find.byType(AdaptiveDashboard),
        matchesGoldenFile('dashboard_$name.png'),
      );
    });
  }
}
// #enddocregion dashboard-golden
