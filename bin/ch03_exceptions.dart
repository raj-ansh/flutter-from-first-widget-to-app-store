// Chapter 3: throwing and handling exceptions.

// #docregion custom
/// Thrown when a payment amount is not acceptable.
class InvalidAmountException implements Exception {
  InvalidAmountException(this.amount, this.reason);

  final double amount;
  final String reason;

  @override
  String toString() => 'InvalidAmountException: $amount ($reason)';
}

double withdraw(double balance, double amount) {
  if (amount <= 0) {
    throw InvalidAmountException(amount, 'must be positive');
  }
  if (amount > balance) {
    throw InvalidAmountException(amount, 'exceeds balance of $balance');
  }
  return balance - amount;
}
// #enddocregion custom

// #docregion rethrow
int parseQuantity(String input) {
  try {
    return int.parse(input);
  } on FormatException catch (e) {
    print('Logging bad input "$input": ${e.message}');
    rethrow; // let the caller decide what to do
  }
}
// #enddocregion rethrow

void main() {
  // #docregion handling
  try {
    final left = withdraw(100, 30);
    print('Remaining: $left');
    withdraw(left, 500);
    print('This line is never reached');
  } on InvalidAmountException catch (e) {
    print('Payment refused: ${e.reason}');
  } catch (e, stackTrace) {
    print('Unexpected error: $e');
    print(stackTrace);
  } finally {
    print('Audit log written'); // always runs
  }
  // #enddocregion handling

  try {
    parseQuantity('12x');
  } on FormatException {
    print('Caller shows "Please enter a whole number"');
  }

  // #docregion error
  // Errors signal programming mistakes; do not catch them in normal code.
  final list = [1, 2, 3];
  try {
    print(list[5]);
  } on RangeError catch (e) {
    print('Bug found: $e');
  }
  // #enddocregion error
}
