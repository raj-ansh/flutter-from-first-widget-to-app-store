// Chapter 5: creating and consuming futures.
import 'dart:async';

// #docregion fetch
/// Simulates a network call that takes some time.
Future<String> fetchUserName(int id) async {
  await Future<void>.delayed(const Duration(milliseconds: 300));
  if (id <= 0) {
    throw ArgumentError.value(id, 'id', 'must be positive');
  }
  return 'user-$id';
}
// #enddocregion fetch

Future<int> fetchOrderCount(String user) async {
  await Future<void>.delayed(const Duration(milliseconds: 200));
  return user.length;
}

Future<double> fetchBalance() =>
    Future.delayed(const Duration(milliseconds: 250), () => 120.5);

Future<void> main() async {
  // #docregion then
  // Callback style: then / catchError / whenComplete.
  await fetchUserName(1)
      .then((name) => print('then: $name'))
      .catchError((Object e) => print('error: $e'))
      .whenComplete(() => print('then-chain finished'));
  // #enddocregion then

  // #docregion await
  // async/await style: reads top to bottom, errors use try/catch.
  try {
    final name = await fetchUserName(2);
    final count = await fetchOrderCount(name);
    print('await: $name has $count orders');
    await fetchUserName(0);
  } on ArgumentError catch (e) {
    print('await caught: ${e.message}');
  }
  // #enddocregion await

  // #docregion parallel
  final stopwatch = Stopwatch()..start();
  // Sequential: about 300 + 250 ms.
  await fetchUserName(3);
  await fetchBalance();
  final sequentialMs = stopwatch.elapsedMilliseconds;

  stopwatch.reset();
  // Parallel: both start at once; about max(300, 250) ms.
  final (name, balance) = await (fetchUserName(3), fetchBalance()).wait;
  final parallelMs = stopwatch.elapsedMilliseconds;
  print('parallel result: $name, $balance');
  print('parallel is faster: ${parallelMs < sequentialMs}');

  final names = await Future.wait([1, 2, 3].map(fetchUserName));
  print(names);
  // #enddocregion parallel

  // #docregion timeout
  try {
    await fetchUserName(4).timeout(const Duration(milliseconds: 100));
  } on TimeoutException {
    print('timed out after 100 ms');
  }
  // #enddocregion timeout

  // #docregion constructors
  final ready = Future.value(42); // already completed with a value
  final later = Future.delayed(const Duration(milliseconds: 10), () => 'later');
  print(await ready);
  print(await later);
  try {
    // Create a failing future only where its error will be handled:
    // a failed future that nobody listens to is an "unhandled error".
    await Future<int>.error(StateError('offline'));
  } on StateError catch (e) {
    print('failed future: ${e.message}');
  }
  // #enddocregion constructors
}
