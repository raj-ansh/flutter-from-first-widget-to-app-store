// #docregion result
/// The outcome of an operation that can fail: either a value or an error.
/// Sealed, so a switch over a Result must handle both cases.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.error);
  final Exception error;
}
// #enddocregion result
