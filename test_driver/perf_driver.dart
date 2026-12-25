// #docregion driver
// Runs on the computer and receives the report from the device. For
// each traceAction it writes build/<key>.timeline.json, which DevTools
// can open, and build/<key>.timeline_summary.json. For each
// watchPerformance it writes build/<key>.performance.json.
import 'package:flutter_driver/flutter_driver.dart' as driver;
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    for (final MapEntry(:key, :value) in (data ?? const {}).entries) {
      final report = value as Map<String, dynamic>;
      if (report.containsKey('traceEvents')) {
        final timeline = driver.Timeline.fromJson(report);
        final summary = driver.TimelineSummary.summarize(timeline);
        await summary.writeTimelineToFile(key, pretty: true);
      } else {
        final name = '$key.performance';
        await writeResponseData(report, testOutputFilename: name);
      }
    }
  },
);
// #enddocregion driver
