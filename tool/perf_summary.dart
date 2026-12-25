// Prints the frame times that test_driver/perf_driver.dart wrote:
//   dart run tool/perf_summary.dart
import 'dart:convert';
import 'dart:io';

// #docregion summary
void main() {
  final files =
      Directory('build')
          .listSync()
          .whereType<File>()
          .where(
            (f) =>
                f.path.endsWith('summary.json') ||
                f.path.endsWith('.performance.json'),
          )
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  stdout.writeln('timeline       frames  avg build  worst build  missed');
  for (final file in files) {
    final s = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final name = file.uri.pathSegments.last.split('.').first;
    stdout.writeln(
      [
        name.padRight(13),
        '${s['frame_count']}'.padLeft(7),
        _ms(s['average_frame_build_time_millis']).padLeft(10),
        _ms(s['worst_frame_build_time_millis']).padLeft(12),
        '${s['missed_frame_build_budget_count']}'.padLeft(7),
      ].join(' '),
    );
  }
}

String _ms(Object? value) => '${(value as num).toStringAsFixed(1)} ms';
// #enddocregion summary
