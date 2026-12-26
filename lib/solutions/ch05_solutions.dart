/// Solutions to the starred exercises of Chapter 5 (Appendix E).
library;

import 'dart:async';
import 'dart:math';

import '../ch05/retry.dart';

// #docregion greet
Future<String> greetLater(String name) async {
  await Future<void>.delayed(const Duration(seconds: 1));
  return 'Hello, $name!';
}

/// [say] is print in a program; tests collect the lines instead.
Future<void> greetBothWays(void Function(String) say) async {
  say(await greetLater('Asha')); // waits here
  // Continues at once and says it later. unawaited() tells the analyzer
  // (and the reader) that not waiting is deliberate.
  unawaited(greetLater('Ben').then(say));
  say('Both started');
}
// #enddocregion greet

// #docregion ticker
/// 3, 2, 1 for ticker(3): one value per second.
Stream<int> ticker(int seconds) async* {
  for (var left = seconds; left > 0; left--) {
    yield left;
    await Future<void>.delayed(const Duration(seconds: 1));
  }
}
// #enddocregion ticker

// #docregion jitter
/// Chapter 5's retry with jitter: each delay is multiplied by a random
/// factor between 0.8 and 1.2, so that many clients that failed at the
/// same moment do not all retry at the same moment. Tests pass a seeded
/// [random], or one that always returns the same value.
Future<T> retryWithJitter<T>(
  Future<T> Function() action, {
  int maxAttempts = 3,
  Duration initialDelay = const Duration(milliseconds: 200),
  Duration attemptTimeout = const Duration(seconds: 10),
  Random? random,
  void Function(Duration delay)? onDelay,
}) async {
  if (maxAttempts < 1) throw ArgumentError.value(maxAttempts, 'maxAttempts');
  final rng = random ?? Random();
  var delay = initialDelay;
  for (var attempt = 1; ; attempt++) {
    try {
      return await action().timeout(attemptTimeout);
    } catch (error) {
      final transient =
          error is TimeoutException || error is RetryableException;
      if (attempt >= maxAttempts || !transient) rethrow;
      final factor = 0.8 + rng.nextDouble() * 0.4; // 0.8 to 1.2
      final jittered = delay * factor;
      onDelay?.call(jittered);
      await Future<void>.delayed(jittered);
      delay *= 2;
    }
  }
}
// #enddocregion jitter
