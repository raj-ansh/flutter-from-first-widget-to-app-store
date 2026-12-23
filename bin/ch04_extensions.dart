// Chapter 4: extension methods and extension types.

// #docregion extension
extension StringFormatting on String {
  /// 'hello world' -> 'Hello World'
  String toTitleCase() =>
      split(' ')
          .where((w) => w.isNotEmpty)
          .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
          .join(' ');

  bool get isValidEmail => RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(this);
}

extension DurationLabel on Duration {
  String get label =>
      inHours > 0 ? '${inHours}h ${inMinutes.remainder(60)}m' : '${inMinutes}m';
}
// #enddocregion extension

// #docregion extension-type
// Zero-cost wrappers: at run time an OrderId *is* an int, but the
// compiler will not let you pass a CustomerId where an OrderId is needed.
extension type const OrderId(int value) {
  bool get isTemporary => value < 0;
}

extension type const CustomerId(int value) {}

String loadOrder(OrderId id) => 'Loading order #${id.value}';
// #enddocregion extension-type

void main() {
  print('the QUICK brown fox'.toTitleCase());
  print('asha@example.com'.isValidEmail);
  print('asha@example'.isValidEmail);
  print(const Duration(minutes: 135).label);
  print(const Duration(minutes: 45).label);

  const order = OrderId(1042);
  const customer = CustomerId(1042);
  print(loadOrder(order));
  // loadOrder(customer); // Error: CustomerId is not an OrderId
  print(customer.value == order.value); // the underlying ints are equal
  print(const OrderId(-1).isTemporary);
}
