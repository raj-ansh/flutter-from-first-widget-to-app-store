// Measures the order history on a real device, in profile mode:
//   flutter drive --profile \
//     --driver=test_driver/perf_driver.dart \
//     --target=integration_test/scroll_performance_test.dart
import 'package:fcr_code/ch21/order_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

// #docregion perf
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final orders = generateOrders(5000);

  testWidgets('scrolling the fast list', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: FastOrderHistory(orders: orders)),
      ),
    );
    final list = find.byType(ListView);

    // Records the timeline while the action runs and stores it in the
    // report under 'scrolling'.
    await binding.traceAction(() async {
      for (var i = 0; i < 5; i++) {
        await tester.fling(list, const Offset(0, -600), 3000);
        await tester.pumpAndSettle();
      }
    }, reportKey: 'scrolling');
  });
  // #enddocregion perf

  // #docregion typing
  for (final (name, history) in [
    ('typing_slow', SlowOrderHistory(orders: orders)),
    ('typing_fast', FastOrderHistory(orders: orders)),
  ]) {
    testWidgets(name, (tester) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: history)));
      // Only frame times, from the engine: cheaper than a full timeline.
      await binding.watchPerformance(() async {
        for (final query in ['a', 'as', 'ash', 'as', 'a', '']) {
          await tester.enterText(find.byType(TextField), query);
          await tester.pumpAndSettle();
        }
      }, reportKey: name);
    });
  }
  // #enddocregion typing
}
