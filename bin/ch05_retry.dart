// Chapter 5 real-world example: a flaky service that succeeds on the third
// attempt, called through retry().
import 'package:fcr_code/ch05/retry.dart';

// #docregion flaky
class FlakyInventoryService {
  int _calls = 0;

  Future<int> stockFor(String sku) async {
    _calls++;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (_calls < 3) {
      throw const RetryableException('503 Service Unavailable');
    }
    return 17;
  }
}
// #enddocregion flaky

Future<void> main() async {
  // #docregion use
  final service = FlakyInventoryService();
  final stock = await retry(
    () => service.stockFor('NB-01'),
    maxAttempts: 4,
    initialDelay: const Duration(milliseconds: 100),
    onRetry: (attempt, error) =>
        print('Attempt $attempt failed ($error); retrying...'),
  );
  print('In stock: $stock');

  try {
    await retry(() => Future<int>.error(const FormatException('Bad JSON')));
  } on FormatException catch (e) {
    print('Not retried: ${e.message}');
  }
  // #enddocregion use
}
