import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

// #docregion store
/// Keeps the sign-in token in the Keychain (iOS, macOS) or in storage
/// encrypted with a key from the Android Keystore.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage(iOptions: _apple);

  // Readable after the first unlock, so background tasks can use it;
  // never synchronized to other devices through iCloud.
  static const _apple = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );
  static const _key = 'auth_token';

  final FlutterSecureStorage _storage;

  Future<String?> read() => _storage.read(key: _key);
  Future<void> save(String token) => _storage.write(key: _key, value: token);
  Future<void> clear() => _storage.delete(key: _key);
}
// #enddocregion store

// #docregion client
/// An http.Client that adds the token to every request, and forgets the
/// token when the server says it is no longer valid (status 401).
class AuthClient extends http.BaseClient {
  AuthClient(this._inner, this._tokens);

  final http.Client _inner;
  final TokenStore _tokens;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final token = await _tokens.read();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    final response = await _inner.send(request);
    if (response.statusCode == 401) await _tokens.clear(); // sign out
    return response;
  }

  @override
  void close() => _inner.close();
}
// #enddocregion client
