// #docregion exceptions
/// Everything that can go wrong when talking to the shop's server.
/// Sealed, so code that reports errors must handle every kind.
sealed class ApiException implements Exception {
  const ApiException();
}

/// No connection: offline, DNS failure, connection refused.
final class NetworkException extends ApiException {
  const NetworkException(this.details);
  final String details;

  @override
  String toString() => 'NetworkException: $details';
}

/// The server did not answer in time.
final class ApiTimeoutException extends ApiException {
  const ApiTimeoutException();
}

/// The server answered with a status code outside 200 to 299.
final class HttpStatusException extends ApiException {
  const HttpStatusException(this.statusCode, [this.body = '']);
  final int statusCode;
  final String body;

  /// Server errors and "too many requests" may succeed if repeated.
  bool get isRetryable => statusCode >= 500 || statusCode == 429;

  @override
  String toString() => 'HttpStatusException: $statusCode';
}

/// The server answered, but not with the data we expected.
final class BadResponseException extends ApiException {
  const BadResponseException(this.details);
  final String details;

  @override
  String toString() => 'BadResponseException: $details';
}
// #enddocregion exceptions

// #docregion message
/// A message for the user. Technical details belong in logs, not here.
String userMessage(ApiException error) => switch (error) {
  NetworkException() => 'No connection. Check your network and try again.',
  ApiTimeoutException() => 'The server is taking too long. Try again.',
  HttpStatusException(statusCode: 401 || 403) => 'Please sign in again.',
  HttpStatusException(statusCode: 404) => 'We could not find that.',
  HttpStatusException(isRetryable: true) =>
    'The server has a problem. Try again in a moment.',
  HttpStatusException() => 'The request was refused.',
  BadResponseException() => 'The server sent something unexpected.',
};
// #enddocregion message
