// Chapter 4: records, patterns and switch expressions.

// #docregion records
// A record bundles several values without declaring a class.
(double min, double max) range(List<double> values) {
  var lo = values.first;
  var hi = values.first;
  for (final v in values) {
    if (v < lo) lo = v;
    if (v > hi) hi = v;
  }
  return (lo, hi);
}

// Records can also have named fields.
({String city, double celsius}) currentWeather() =>
    (city: 'Bengaluru', celsius: 27.5);
// #enddocregion records

// #docregion switch
String describeHttpStatus(int code) => switch (code) {
  200 || 201 || 204 => 'Success',
  301 || 302 => 'Redirect',
  400 => 'Bad request',
  401 || 403 => 'Not allowed',
  404 => 'Not found',
  >= 500 && < 600 => 'Server error',
  _ => 'Unexpected status $code',
};
// #enddocregion switch

// #docregion json
/// Reads a user from decoded JSON, validating its shape with a pattern.
String greetingFromJson(Object? json) {
  if (json case {'name': final String name, 'age': final int age}
      when age >= 18) {
    return 'Welcome, $name';
  }
  if (json case {'name': final String name}) {
    return 'Hello, $name (age unknown or under 18)';
  }
  return 'Invalid user data';
}
// #enddocregion json

void main() {
  // #docregion destructure
  final (low, high) = range([12.5, 3.0, 8.25, 19.75]);
  print('Range: $low to $high');

  final (:city, :celsius) = currentWeather();
  print('$city is $celsius °C');

  final weather = currentWeather();
  print(weather.city); // named fields are accessed by name

  var a = 1;
  var b = 2;
  (a, b) = (b, a); // swap with a record pattern
  print('a=$a b=$b');

  // Records have value equality.
  print((1, 'x') == (1, 'x'));
  // #enddocregion destructure

  for (final code in [200, 302, 404, 503, 999]) {
    print('$code: ${describeHttpStatus(code)}');
  }

  print(greetingFromJson({'name': 'Kiran', 'age': 34}));
  print(greetingFromJson({'name': 'Tara', 'age': 12}));
  print(greetingFromJson({'id': 7}));
  print(greetingFromJson('not a map'));

  // #docregion list-pattern
  final command = ['move', '10', '20'];
  switch (command) {
    case ['move', final x, final y]:
      print('Move to ($x, $y)');
    case ['say', ...final words]:
      print(words.join(' '));
    default:
      print('Unknown command');
  }
  // #enddocregion list-pattern
}
