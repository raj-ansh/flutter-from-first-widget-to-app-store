// Chapter 4: classes, constructors, getters, setters and privacy.

// #docregion basic
class BankAccount {
  // Generative constructor with "initializing formals" (this.owner).
  BankAccount(this.owner, {double openingBalance = 0})
    : _balance = openingBalance {
    _count++;
  }

  // Named constructor that redirects to the main constructor.
  BankAccount.savings(String owner) : this(owner, openingBalance: 100);

  final String owner; // set once in the constructor
  double _balance; // private to this library (leading underscore)
  static int _count = 0; // shared by all instances

  String? _nickname;

  double get balance => _balance; // read-only from outside

  // A getter and setter pair with validation.
  String get nickname => _nickname ?? owner;
  set nickname(String value) {
    if (value.trim().isEmpty) {
      throw ArgumentError('Nickname cannot be blank');
    }
    _nickname = value.trim();
  }

  static int get accountsOpened => _count;

  void deposit(double amount) {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    _balance += amount;
  }

  @override
  String toString() => 'BankAccount($owner, $_balance)';
}
// #enddocregion basic

// #docregion constructors
class Temperature {
  // const constructor: all fields must be final.
  const Temperature.celsius(this.celsius);

  // Initializer list computes a field before the body runs.
  Temperature.fahrenheit(double f) : celsius = (f - 32) * 5 / 9;

  // A factory constructor can return a cached or a subtype instance.
  factory Temperature.parse(String text) {
    final value = double.parse(text.substring(0, text.length - 1));
    return text.endsWith('F')
        ? Temperature.fahrenheit(value)
        : Temperature.celsius(value);
  }

  final double celsius;

  double get fahrenheit => celsius * 9 / 5 + 32;
}
// #enddocregion constructors

void main() {
  final a = BankAccount('Neha', openingBalance: 50)..deposit(25);
  final b = BankAccount.savings('Omar');
  a.nickname = '  Holiday fund ';
  print(a);
  print(a.nickname);
  print(b.balance);
  print('Accounts opened: ${BankAccount.accountsOpened}');

  const freezing = Temperature.celsius(0);
  final hot = Temperature.parse('104F');
  print(freezing.fahrenheit);
  print(hot.celsius.toStringAsFixed(1));
  print(identical(const Temperature.celsius(0), freezing)); // canonical
}
