import '../../ch16/api_client.dart';
import '../../ch16/api_exception.dart';
import '../domain/inspection.dart';

// #docregion api
/// What SiteCheck needs from its server. The rest of the app depends on
/// this interface; tests and the demo use a fake, the app uses HTTP.
abstract interface class SiteCheckApi {
  /// Returns a token, or throws [HttpStatusException] 401 when the email
  /// or password is wrong.
  Future<String> signIn(String email, String password);

  /// The inspections assigned to the signed-in inspector.
  Future<List<Inspection>> fetchInspections();

  /// Sends a finished inspection. Sending the same report twice has the
  /// same effect as sending it once, so a lost answer can be retried.
  Future<void> submit(Inspection inspection);
}
// #enddocregion api

// #docregion http
/// [SiteCheckApi] over HTTP, with Chapter 16's [ApiClient]. Any problem,
/// including a reply in the wrong shape, becomes an [ApiException].
class HttpSiteCheckApi implements SiteCheckApi {
  HttpSiteCheckApi(this._client);

  final ApiClient _client;

  @override
  Future<String> signIn(String email, String password) async {
    final json = await _client.postJson('/session', {
      'email': email,
      'password': password,
    });
    return switch (json) {
      {'token': final String token} => token,
      _ => throw const BadResponseException('No token in the reply'),
    };
  }

  @override
  Future<List<Inspection>> fetchInspections() async {
    final json = await _client.getJson('/inspections');
    try {
      return [
        for (final item in json as List<Object?>)
          Inspection.fromJson(item as Map<String, Object?>),
      ];
    } catch (e) {
      // A missing field (TypeError), an unknown status (ArgumentError) or
      // a bad date (FormatException) means the reply is not what we expect.
      if (e is TypeError || e is ArgumentError || e is FormatException) {
        throw BadResponseException('Unexpected inspections: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> submit(Inspection inspection) =>
      _client.patchJson('/inspections/${inspection.id}', {
        'status': InspectionStatus.submitted.name,
        'items': [for (final item in inspection.items) item.toJson()],
      });
}
// #enddocregion http
