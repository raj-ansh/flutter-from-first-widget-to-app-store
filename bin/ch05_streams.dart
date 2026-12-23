// Chapter 5: streams.
import 'dart:async';

// #docregion generator
/// An async generator: yields a countdown, one value per tick.
Stream<int> countdown(
  int from, {
  Duration tick = const Duration(milliseconds: 50),
}) async* {
  for (var i = from; i >= 0; i--) {
    await Future<void>.delayed(tick);
    yield i;
  }
}
// #enddocregion generator

Future<void> main() async {
  // #docregion await-for
  await for (final value in countdown(3)) {
    print('countdown: $value');
  }
  // #enddocregion await-for

  // #docregion listen
  final subscription = countdown(10).listen(
    (value) => print('listen: $value'),
    onError: (Object e) => print('error: $e'),
    onDone: () => print('this is never printed: we cancel first'),
  );
  await Future<void>.delayed(const Duration(milliseconds: 130));
  await subscription.cancel(); // stop listening and free resources
  print('canceled');
  // #enddocregion listen

  // #docregion transform
  final evensSquared = await Stream.fromIterable([1, 2, 3, 4, 5, 6])
      .where((n) => n.isEven)
      .map((n) => n * n)
      .toList();
  print(evensSquared);

  final distinct = await Stream.fromIterable(['a', 'a', 'b', 'b', 'a'])
      .distinct()
      .toList();
  print(distinct);
  // #enddocregion transform

  // #docregion controller
  final controller = StreamController<String>.broadcast();
  final a = controller.stream.listen((m) => print('listener A: $m'));
  final b = controller.stream
      .where((m) => m.startsWith('!'))
      .listen((m) => print('listener B (alerts only): $m'));

  controller.add('hello');
  controller.add('!disk almost full');
  await Future<void>.delayed(Duration.zero); // let listeners run
  await controller.close();
  await a.cancel();
  await b.cancel();
  // #enddocregion controller

  // #docregion errors
  final withError = Stream<int>.fromIterable([1, 2, 3]).map((n) {
    if (n == 2) throw FormatException('bad item $n');
    return n;
  });
  await withError
      .handleError((Object e) => print('handled: $e'))
      .forEach((n) => print('value: $n'));
  // #enddocregion errors
}
