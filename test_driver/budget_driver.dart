// Appendix E, Exercise 21.3: Chapter 21's driver with a frame budget.
//   flutter drive --profile \
//     --driver=test_driver/budget_driver.dart \
//     --target=integration_test/scroll_performance_test.dart
// #docregion budget
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart' as driver;
import 'package:integration_test/integration_test_driver.dart';

/// The 90th percentile frame build time may not exceed one 60 Hz frame.
const budgetMillis = 16.0;

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    for (final MapEntry(:key, :value) in (data ?? const {}).entries) {
      final report = value as Map<String, dynamic>;
      if (!report.containsKey('traceEvents')) continue;
      final summary = driver.TimelineSummary.summarize(
        driver.Timeline.fromJson(report),
      );
      await summary.writeTimelineToFile(key, pretty: true);

      if (key != 'scrolling') continue;
      final p90 = summary.computePercentileFrameBuildTimeMillis(90);
      stdout.writeln(
        'scrolling: 90th percentile build ${p90.toStringAsFixed(1)} ms, '
        'budget $budgetMillis ms',
      );
      if (p90 > budgetMillis) {
        // A non-zero exit code fails `flutter drive`, and with it CI.
        stderr.writeln('Frame budget exceeded.');
        exit(1);
      }
    }
  },
);
// #enddocregion budget
