// Chapter 3: lists, sets, maps and collection operations.
void main() {
  // #docregion lists
  final fruits = <String>['apple', 'banana'];
  fruits.add('cherry');
  fruits.insert(0, 'mango');
  print(fruits); // [mango, apple, banana, cherry]
  print(fruits.first);
  print(fruits[2]);
  print(fruits.length);
  fruits.remove('apple');
  print(fruits.contains('apple'));
  // #enddocregion lists

  // #docregion sets
  // The analyzer warns about the duplicate; it is here to show the behavior.
  // ignore: equal_elements_in_set
  final tags = <String>{'sale', 'new', 'sale'};
  print(tags); // duplicates are ignored: {sale, new}
  final other = {'new', 'featured'};
  print(tags.union(other));
  print(tags.intersection(other));
  // #enddocregion sets

  // #docregion maps
  final prices = <String, double>{'pen': 1.5, 'notebook': 3.25};
  prices['eraser'] = 0.75;
  print(prices['pen']);
  print(prices['stapler']); // missing key: null
  print(prices.containsKey('notebook'));
  for (final entry in prices.entries) {
    print('${entry.key}: ${entry.value}');
  }
  // #enddocregion maps

  // #docregion operations
  final scores = [72, 95, 58, 88, 64];
  final passed = scores.where((s) => s >= 60).toList();
  final curved = scores.map((s) => s + 5).toList();
  final total = scores.fold<int>(0, (sum, s) => sum + s);
  final sorted = [...scores]..sort();
  print(passed); // [72, 95, 88, 64]
  print(curved);
  print('Average: ${(total / scores.length).toStringAsFixed(1)}');
  print(sorted);
  print(scores.any((s) => s > 90));
  print(scores.every((s) => s > 50));
  // #enddocregion operations

  // #docregion control
  const isAdmin = true;
  final extra = ['reports', 'billing'];
  final menu = [
    'home',
    'orders',
    if (isAdmin) 'admin', // collection if
    ...extra, // spread
    for (var i = 1; i <= 2; i++) 'help-$i', // collection for
  ];
  print(menu);
  // #enddocregion control

  // #docregion immutable
  const weekdays = ['Mon', 'Tue', 'Wed']; // deeply immutable
  final readOnly = List<String>.unmodifiable(fruits);
  try {
    readOnly.add('kiwi');
  } on UnsupportedError {
    print('Cannot modify an unmodifiable list');
  }
  print(weekdays.length);
  // #enddocregion immutable
}
