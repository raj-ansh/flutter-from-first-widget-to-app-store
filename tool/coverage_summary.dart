// Prints line coverage per file from coverage/lcov.info, without
// installing lcov. Run from the project folder:
//   flutter test --coverage
//   dart run tool/coverage_summary.dart lib/ch20
// #docregion summary
import 'dart:io';

/// Generated code is not worth counting.
final ignored = [RegExp(r'\.g\.dart$'), RegExp(r'^lib/l10n/')];

void main(List<String> args) {
  final prefix = args.isEmpty ? 'lib/' : args.first;
  final found = <String, int>{}; // lines that can run
  final hit = <String, int>{}; // lines that ran
  var file = '';

  for (final line in File('coverage/lcov.info').readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      file = line.substring(3).replaceAll(r'\', '/'); // Windows paths
    } else if (line.startsWith('LF:')) {
      found[file] = int.parse(line.substring(3));
    } else if (line.startsWith('LH:')) {
      hit[file] = int.parse(line.substring(3));
    }
  }

  final files =
      found.keys
          .where((f) => f.startsWith(prefix))
          .where((f) => !ignored.any((pattern) => pattern.hasMatch(f)))
          .toList()
        ..sort();
  var totalFound = 0, totalHit = 0;
  for (final f in files) {
    totalFound += found[f]!;
    totalHit += hit[f] ?? 0;
    stdout.writeln('${percent(hit[f] ?? 0, found[f]!)}  $f');
  }
  stdout.writeln(
    '${percent(totalHit, totalFound)}  total ($totalHit of $totalFound)',
  );
}

String percent(int hit, int found) =>
    '${(found == 0 ? 100 : hit * 100 / found).toStringAsFixed(1)}%'.padLeft(6);
// #enddocregion summary
