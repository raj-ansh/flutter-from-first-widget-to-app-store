// Chapter 4: value equality and operator overloading.

// #docregion money
/// An amount of money stored as integer cents to avoid rounding errors.
class Money implements Comparable<Money> {
  const Money(this.cents, [this.currency = 'USD']);

  Money.fromDouble(double amount, [String currency = 'USD'])
    : this((amount * 100).round(), currency);

  final int cents;
  final String currency;

  Money operator +(Money other) {
    _checkCurrency(other);
    return Money(cents + other.cents, currency);
  }

  Money operator *(int factor) => Money(cents * factor, currency);

  bool operator >(Money other) => compareTo(other) > 0;

  @override
  int compareTo(Money other) {
    _checkCurrency(other);
    return cents.compareTo(other.cents);
  }

  void _checkCurrency(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Cannot mix $currency and ${other.currency}');
    }
  }

  // Two Money objects are equal when their values are equal.
  @override
  bool operator ==(Object other) =>
      other is Money && other.cents == cents && other.currency == currency;

  // Equal objects must have equal hash codes.
  @override
  int get hashCode => Object.hash(cents, currency);

  @override
  String toString() =>
      '$currency ${(cents ~/ 100)}.${(cents % 100).toString().padLeft(2, '0')}';
}
// #enddocregion money

void main() {
  const coffee = Money(350);
  final total = coffee * 2 + Money.fromDouble(1.25);
  print(total);
  print(total == const Money(825)); // value equality
  print(total > coffee);
  print({const Money(100), Money.fromDouble(1.0)}.length); // set uses ==
  final prices = [const Money(900), const Money(250), const Money(475)]..sort();
  print(prices);
}
