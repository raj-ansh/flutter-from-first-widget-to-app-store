// Chapter 3: functions, parameters, closures and typedefs.

// #docregion basic
int add(int a, int b) {
  return a + b;
}

// Arrow syntax for single-expression functions.
int multiply(int a, int b) => a * b;
// #enddocregion basic

// #docregion params
// Optional positional parameters go in square brackets.
String greet(String name, [String greeting = 'Hello']) => '$greeting, $name!';

// Named parameters go in curly braces; `required` makes one mandatory.
String formatPrice({
  required double amount,
  String currency = 'USD',
  int decimals = 2,
}) {
  return '$currency ${amount.toStringAsFixed(decimals)}';
}
// #enddocregion params

// #docregion typedef
typedef PriceRule = double Function(double price);

double applyRules(double price, List<PriceRule> rules) {
  var result = price;
  for (final rule in rules) {
    result = rule(result);
  }
  return result;
}
// #enddocregion typedef

// #docregion closure
// Returns a function that remembers `step` (a closure).
int Function() makeCounter({int step = 1}) {
  var count = 0;
  return () {
    count += step;
    return count;
  };
}
// #enddocregion closure

void main() {
  print(add(2, 3));
  print(multiply(4, 5));
  print(greet('Meera'));
  print(greet('Meera', 'Welcome'));
  print(formatPrice(amount: 9.5));
  print(formatPrice(amount: 1200, currency: 'INR', decimals: 0));

  // #docregion firstclass
  // Functions are objects: store them in variables and pass them around.
  double addTax(double price) => price * 1.18;
  final rules = <PriceRule>[
    (price) => price * 0.9, // an anonymous function: 10% off
    addTax, // a named local function
  ];

  print(applyRules(100, rules).toStringAsFixed(2));

  // A tear-off passes an existing function without calling it.
  final names = ['zara', 'amit', 'li'];
  names.map((n) => n.toUpperCase()).forEach(print);
  // #enddocregion firstclass

  final counter = makeCounter(step: 2);
  print(counter());
  print(counter());

  // #docregion cascade
  final buffer = StringBuffer()
    ..write('Order ')
    ..write('#1042')
    ..write(' confirmed');
  print(buffer.toString());
  // #enddocregion cascade
}
