// Chapter 4: enhanced enums and generics.

// #docregion enum
enum OrderStatus {
  pending('Pending', canCancel: true),
  paid('Paid', canCancel: true),
  shipped('Shipped'),
  delivered('Delivered'),
  canceled('Canceled');

  const OrderStatus(this.label, {this.canCancel = false});

  final String label;
  final bool canCancel;

  bool get isFinal => this == delivered || this == canceled;

  OrderStatus? get next => switch (this) {
    pending => paid,
    paid => shipped,
    shipped => delivered,
    delivered || canceled => null,
  };
}
// #enddocregion enum

// #docregion generic-class
/// A tiny in-memory store that works for any type with an id.
abstract interface class HasId {
  String get id;
}

class InMemoryRepository<T extends HasId> {
  final Map<String, T> _items = {};

  void save(T item) => _items[item.id] = item;

  T? findById(String id) => _items[id];

  List<T> where(bool Function(T item) test) =>
      _items.values.where(test).toList();

  int get count => _items.length;
}

class Product implements HasId {
  const Product(this.id, this.name, this.price);

  @override
  final String id;
  final String name;
  final double price;

  @override
  String toString() => 'Product($id, $name)';
}
// #enddocregion generic-class

// #docregion generic-function
/// Returns the item with the largest key, or null for an empty list.
///
/// The key type is `Comparable<Object>` rather than a second type
/// parameter because `double` implements `Comparable<num>`, not
/// `Comparable<double>`.
T? maxBy<T>(List<T> items, Comparable<Object> Function(T) key) {
  if (items.isEmpty) return null;
  var best = items.first;
  for (final item in items.skip(1)) {
    if (key(item).compareTo(key(best)) > 0) best = item;
  }
  return best;
}
// #enddocregion generic-function

void main() {
  for (final status in OrderStatus.values) {
    print(
      '${status.name.padRight(9)} ${status.label.padRight(9)} '
      'cancel=${status.canCancel} next=${status.next?.label}',
    );
  }
  print(OrderStatus.values.byName('shipped').isFinal);

  final repo = InMemoryRepository<Product>()
    ..save(const Product('p1', 'Desk lamp', 24.0))
    ..save(const Product('p2', 'Office chair', 149.0))
    ..save(const Product('p3', 'Monitor arm', 59.5));
  print(repo.count);
  print(repo.findById('p2'));
  print(repo.where((p) => p.price < 60));

  final products = repo.where((_) => true);
  // Give the result a type: inside print(), whose parameter is Object?,
  // Dart would infer T as Object and `p.price` would not compile.
  final Product? priciest = maxBy(products, (p) => p.price);
  final Product? none = maxBy(<Product>[], (p) => p.price);
  print(priciest);
  print(none);
}
