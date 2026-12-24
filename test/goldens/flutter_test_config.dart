// #docregion config
// flutter test runs testExecutable() before every test file in this
// folder and its subfolders.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // flutter test has already set a comparator for the current test file.
  final local = goldenFileComparator as LocalFileComparator;
  goldenFileComparator = TolerantComparator(
    local.basedir.resolve('receipt_card_test.dart'),
    tolerance: 0.005, // up to 0.5% of the pixels may differ
  );
  await testMain();
}

/// Passes when only a small share of the pixels differ, for example
/// after an engine update changes anti-aliasing slightly.
class TolerantComparator extends LocalFileComparator {
  TolerantComparator(super.testFile, {required this.tolerance});

  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) {
      if (!result.passed) {
        debugPrint('$golden differs by ${result.diffPercent * 100}%');
      }
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
// #enddocregion config
