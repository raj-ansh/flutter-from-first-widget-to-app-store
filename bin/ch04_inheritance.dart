// Chapter 4: abstract classes, inheritance, interfaces and mixins.

// #docregion abstract
abstract class Shape {
  const Shape();

  double get area; // abstract getter: subclasses must implement it

  String describe() => '$runtimeType with area ${area.toStringAsFixed(2)}';
}

class Rectangle extends Shape {
  const Rectangle(this.width, this.height);

  final double width;
  final double height;

  @override
  double get area => width * height;
}

class Square extends Rectangle {
  const Square(double side) : super(side, side);

  @override
  String describe() => 'Square! ${super.describe()}';
}

class Circle extends Shape {
  const Circle(this.radius);

  final double radius;

  @override
  double get area => 3.14159 * radius * radius;
}
// #enddocregion abstract

// #docregion interface
// Every class defines an implicit interface. `implements` promises to
// provide all of its members, without inheriting any code.
class Logger {
  void log(String message) => print('LOG: $message');
}

class MemoryLogger implements Logger {
  final List<String> lines = [];

  @override
  void log(String message) => lines.add(message);
}
// #enddocregion interface

// #docregion mixin
// A mixin adds reusable behavior to classes that do not share a parent.
mixin Timestamped {
  DateTime? updatedAt;

  void touch() => updatedAt = DateTime(2026, 3, 1, 9, 30);
}

mixin Validatable {
  List<String> validate();

  bool get isValid => validate().isEmpty;
}

class CustomerProfile with Timestamped, Validatable {
  CustomerProfile(this.email);

  String email;

  @override
  List<String> validate() => [if (!email.contains('@')) 'Email must contain @'];
}
// #enddocregion mixin

void main() {
  const shapes = <Shape>[Rectangle(2, 3), Square(2), Circle(1)];
  for (final s in shapes) {
    print(s.describe());
  }

  final Logger logger = MemoryLogger();
  logger.log('started');
  print((logger as MemoryLogger).lines);

  final profile = CustomerProfile('not-an-email')..touch();
  print(profile.isValid);
  print(profile.validate());
  print(profile.updatedAt);
}
