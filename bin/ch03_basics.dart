// Chapter 3: variables, type inference and built-in types.
void main() {
  // #docregion variables
  var city = 'Pune'; // inferred as String
  final String country = 'India'; // explicit type
  final createdAt = DateTime(2026, 1, 15); // assigned once, at run time
  const maxItems = 50; // compile-time constant

  city = 'Mumbai'; // OK: var can be reassigned
  // country = 42;  // Error: a String variable cannot hold an int
  // maxItems = 60; // Error: constants cannot be reassigned

  print('$city, $country');
  print('Created on ${createdAt.year}-${createdAt.month}');
  print('Limit: $maxItems');
  // #enddocregion variables

  // #docregion numbers
  final int quantity = 7;
  final double price = 19.99;
  num anyNumber = 3; // int or double
  anyNumber = 3.5;

  print(quantity / 2); // division always returns a double
  print(quantity ~/ 2); // integer division
  print(quantity % 2); // remainder
  print((price * quantity).toStringAsFixed(2));
  print(int.parse('42') + double.parse('0.5'));
  print(anyNumber.runtimeType);
  // #enddocregion numbers

  // #docregion strings
  const first = 'Asha';
  const last = 'Verma';
  const shop = "Verma's Books"; // double quotes avoid escaping the apostrophe
  final full = '$first $last';
  final shout = '${full.toUpperCase()}!';
  const multiLine = '''
Dear customer,
Your order has shipped.''';
  const rawPath = r'C:\data\new'; // raw string: backslashes are literal

  print(shout);
  print(shop);
  print(multiLine);
  print(rawPath);
  print('Length: ${full.length}, contains "Ash": ${full.contains('Ash')}');
  // #enddocregion strings

  // #docregion booleans
  final isAdult = 21 >= 18;
  final hasTicket = false;
  print('Can enter: ${isAdult && hasTicket}');
  // if (1) {}  // Error: conditions must be bool, not int
  // #enddocregion booleans
}
