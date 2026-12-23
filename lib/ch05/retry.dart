/// Chapter 5 real-world example: calling an unreliable service with a
/// timeout, retries and exponential backoff.
library;

import 'dart:async';

// #docregion retry
/// Runs [action] and retries it when it fails.
///
/// * Each attempt is limited by [attemptTimeout].
/// * Between attempts, waits [initialDelay], then twice as long, and so on.
/// * [retryIf] decides which errors are worth retrying. By default only
///   timeouts and [RetryableException]s are retried; anything else is
///   rethrown immediately.
/// * [onRetry] is called before each retry, for logging.
Future<T> retry<T>(
  Future<T> Function() action, {
  int maxAttempts = 3,
  Duration initialDelay = const Duration(milliseconds: 200),
  Duration attemptTimeout = const Duration(seconds: 10),
  bool Function(Object error) retryIf = _isTransient,
  void Function(int attempt, Object error)? onRetry,
}) async {
  if (maxAttempts < 1) throw ArgumentError.value(maxAttempts, 'maxAttempts');
  var delay = initialDelay;
  for (var attempt = 1; ; attempt++) {
    try {
      return await action().timeout(attemptTimeout);
    } catch (error) {
      final canRetry = attempt < maxAttempts && retryIf(error);
      if (!canRetry) rethrow;
      onRetry?.call(attempt, error);
      await Future<void>.delayed(delay);
      delay *= 2; // exponential backoff
    }
  }
}

/// An error that is expected to go away if the operation is repeated,
/// such as "service temporarily unavailable".
class RetryableException implements Exception {
  const RetryableException(this.message);
  final String message;

  @override
  String toString() => 'RetryableException: $message';
}

bool _isTransient(Object error) =>
    error is TimeoutException || error is RetryableException;
// #enddocregion retry

// #docregion debounce
extension Debounce<T> on Stream<T> {
  /// Emits a value only after [duration] has passed without a newer value.
  ///
  /// Typical use: wait until the user stops typing before searching.
  Stream<T> debounce(Duration duration) {
    Timer? timer;
    late StreamController<T> controller;
    StreamSubscription<T>? subscription;

    controller = StreamController<T>(
      onListen: () {
        subscription = listen(
          (value) {
            timer?.cancel();
            timer = Timer(duration, () => controller.add(value));
          },
          onError: controller.addError,
          onDone: () {
            timer?.cancel();
            controller.close();
          },
        );
      },
      onCancel: () {
        timer?.cancel();
        return subscription?.cancel();
      },
    );
    return controller.stream;
  }
}
// #enddocregion debounce
