import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:fcr_code/ch05/retry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('retries transient failures and then succeeds', () async {
    var calls = 0;
    final result = await retry(() async {
      calls++;
      if (calls < 3) throw const RetryableException('busy');
      return 'ok';
    }, initialDelay: const Duration(milliseconds: 1));
    expect(result, 'ok');
    expect(calls, 3);
  });

  test('gives up after maxAttempts', () async {
    var calls = 0;
    await expectLater(
      retry<String>(
        () async {
          calls++;
          throw const RetryableException('down');
        },
        maxAttempts: 2,
        initialDelay: const Duration(milliseconds: 1),
      ),
      throwsA(isA<RetryableException>()),
    );
    expect(calls, 2);
  });

  test('does not retry non-transient errors', () async {
    var calls = 0;
    await expectLater(
      retry<String>(() async {
        calls++;
        throw const FormatException('bad');
      }),
      throwsFormatException,
    );
    expect(calls, 1);
  });

  test('a slow attempt times out and is retried', () async {
    var calls = 0;
    final result = await retry(
      () async {
        calls++;
        if (calls == 1) await Future<void>.delayed(const Duration(seconds: 1));
        return calls;
      },
      attemptTimeout: const Duration(milliseconds: 20),
      initialDelay: const Duration(milliseconds: 1),
    );
    expect(result, 2);
  });

  // #docregion debounce-test
  test('debounce emits only the last value of a burst', () {
    // Fake time: the pauses take no real time, and a busy computer
    // cannot change the result (Chapter 20).
    fakeAsync((async) {
      final controller = StreamController<String>();
      final results = <String>[];
      controller.stream
          .debounce(const Duration(milliseconds: 300))
          .listen(results.add);

      controller
        ..add('f')
        ..add('fl')
        ..add('flu');
      async.elapse(const Duration(milliseconds: 299));
      expect(results, isEmpty); // still inside the pause
      async.elapse(const Duration(milliseconds: 1));
      expect(results, ['flu']); // only the last value of the burst

      controller.add('flutter');
      async.elapse(const Duration(milliseconds: 300));
      expect(results, ['flu', 'flutter']);
      controller.close();
    });
  });
  // #enddocregion debounce-test
}
