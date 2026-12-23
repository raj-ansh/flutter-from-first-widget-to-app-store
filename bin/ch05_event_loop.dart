// Chapter 5: the order in which Dart runs synchronous code, microtasks
// and events.
import 'dart:async';

void main() {
  // #docregion order
  print('1. main starts');

  Future(() => print('5. event-queue task (Future)'));
  Future.delayed(Duration.zero, () => print('6. delayed task'));
  scheduleMicrotask(() => print('3. microtask'));
  Future.value('done').then((v) => print('4. then() on a completed future'));

  print('2. main ends');
  // #enddocregion order
}
