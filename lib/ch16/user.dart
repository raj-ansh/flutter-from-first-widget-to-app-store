import '../ch08/registration_page.dart' show Registration;
import 'api_client.dart';
import 'api_exception.dart';

// #docregion user
/// A user account, converted to and from JSON by hand.
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  /// Checks every field and its type, and rejects anything else.
  factory User.fromJson(Map<String, Object?> json) => switch (json) {
    {
      'id': final int id,
      'name': final String name,
      'email': final String email,
      'created_at': final String createdAt,
    } =>
      User(
        id: id,
        name: name,
        email: email,
        createdAt: DateTime.parse(createdAt),
      ),
    _ => throw FormatException('Not a user: $json'),
  };

  final int id;
  final String name;
  final String email;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'created_at': createdAt.toUtc().toIso8601String(),
  };
}
// #enddocregion user

// #docregion register
/// Creates accounts: the real implementation of Chapter 8's callback.
class UserApi {
  UserApi(this._client);

  final ApiClient _client;

  Future<User> register(Registration registration) async {
    final json = await _client.postJson('/users', {
      'name': registration.name,
      'email': registration.email,
      'phone': registration.phone,
      'country': registration.country,
      'birth_date': _date(registration.birthDate),
      'newsletter': registration.newsletter,
    });
    try {
      return switch (json) {
        Map<String, Object?>() => User.fromJson(json),
        _ => throw const FormatException('Expected an object'),
      };
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  /// '2001-02-03': a date without a time or time zone.
  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
// #enddocregion register
