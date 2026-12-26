import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../ch05/retry.dart';
import 'api_exception.dart';

// #docregion client
/// A small JSON client for one server: builds URLs, sets headers,
/// applies timeouts, retries safe requests, and turns every failure into
/// an [ApiException].
class ApiClient {
  ApiClient(
    this._http, {
    required this.baseUrl,
    this.timeout = const Duration(seconds: 10),
    this.retryDelay = const Duration(milliseconds: 200),
  });

  final http.Client _http;
  final Uri baseUrl;
  final Duration timeout;
  final Duration retryDelay;

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=utf-8',
  };

  /// GET requests are safe to repeat, so transient failures are retried
  /// with the helper from Chapter 5.
  Future<Object?> getJson(String path, {Map<String, String>? query}) =>
      _guardTimeout(
        () => retry(
          () => _send(() => _http.get(_uri(path, query), headers: _headers)),
          attemptTimeout: timeout,
          initialDelay: retryDelay,
          retryIf: _isTransient,
        ),
      );

  /// POST and PATCH change data on the server: they are sent only once.
  Future<Object?> postJson(String path, Object? body) =>
      _sendOnce(_http.post, path, body);

  Future<Object?> patchJson(String path, Object? body) =>
      _sendOnce(_http.patch, path, body);

  Future<Object?> _sendOnce(_Write write, String path, Object? body) =>
      _guardTimeout(
        () => _send(
          () => write(_uri(path), headers: _headers, body: jsonEncode(body)),
        ).timeout(timeout),
      );

  Uri _uri(String path, [Map<String, String>? query]) =>
      baseUrl.replace(path: '${baseUrl.path}$path', queryParameters: query);

  Future<Object?> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request();
    } on http.ClientException catch (e) {
      throw NetworkException(e.message);
    }
    final status = response.statusCode;
    if (status < 200 || status > 299) {
      throw HttpStatusException(status, response.body);
    }
    if (response.bodyBytes.isEmpty) return null;
    try {
      // Decode the bytes as UTF-8 ourselves: response.body falls back to
      // Latin-1 when the server omits the JSON content type.
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException('Invalid JSON: ${e.message}');
    }
  }

  static Future<T> _guardTimeout<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on TimeoutException {
      throw const ApiTimeoutException();
    }
  }

  static bool _isTransient(Object error) => switch (error) {
    TimeoutException() || NetworkException() => true,
    HttpStatusException(:final isRetryable) => isRetryable,
    _ => false,
  };
  // #enddocregion client

  // #docregion delete
  /// DELETE is idempotent: deleting twice leaves the server in the same
  /// state as deleting once. So, like GET, it is retried.
  Future<void> deleteJson(String path) => _guardTimeout(() async {
    try {
      await retry(
        () => _send(() => _http.delete(_uri(path), headers: _headers)),
        attemptTimeout: timeout,
        initialDelay: retryDelay,
        retryIf: _isTransient,
      );
    } on HttpStatusException catch (e) {
      // If an earlier attempt deleted it but its answer was lost, the
      // retry finds nothing. Either way the resource is gone.
      if (e.statusCode != 404) rethrow;
    }
  });
  // #enddocregion delete
  // #docregion client
}
// #enddocregion client

typedef _Write = Future<http.Response> Function(
  Uri url, {
  Map<String, String>? headers,
  Object? body,
});
