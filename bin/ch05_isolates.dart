// Chapter 5: running CPU-heavy work on another isolate.
import 'dart:convert';
import 'dart:isolate';

// #docregion isolate
/// Builds a large JSON document and parses it: deliberately expensive.
int parseAndCount(int itemCount) {
  final items = List.generate(
    itemCount,
    (i) => {'id': i, 'name': 'Item $i', 'price': i * 1.5},
  );
  final text = jsonEncode(items);
  final decoded = jsonDecode(text) as List<Object?>;
  return decoded.length;
}

Future<void> main() async {
  // Isolate.run starts a new isolate, runs the function there, returns the
  // result and shuts the isolate down. The main isolate stays responsive.
  final count = await Isolate.run(() => parseAndCount(200000));
  print('Parsed $count items on a background isolate');
}
// #enddocregion isolate
