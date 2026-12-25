// Leak tracking for every test in this folder. It is experimental: the
// API may change between Flutter releases.
import 'dart:async';

import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

// #docregion config
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  LeakTesting.enable(); // track every test in this folder
  LeakTesting.settings = LeakTesting.settings.withCreationStackTrace();
  await testMain();
}
// #enddocregion config
