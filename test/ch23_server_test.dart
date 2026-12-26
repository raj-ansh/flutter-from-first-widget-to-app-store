// Runs SiteCheck's HTTP layer against the real local server in
// tool/sitecheck_server.dart. Only plain test() is used here: testWidgets
// installs a fake HTTP layer that answers every request with 400.
import 'dart:convert';

import 'package:fcr_code/ch15/data/result.dart';
import 'package:fcr_code/ch16/api_client.dart';
import 'package:fcr_code/ch16/api_exception.dart';
import 'package:fcr_code/ch17/json_file_store.dart';
import 'package:fcr_code/ch17/token_store.dart';
import 'package:fcr_code/ch23/data/inspection_repository.dart';
import 'package:fcr_code/ch23/data/inspection_store.dart';
import 'package:fcr_code/ch23/data/sitecheck_api.dart';
import 'package:fcr_code/ch23/domain/inspection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../tool/sitecheck_server.dart';

/// Keeps the token in memory instead of the Keychain or Keystore.
class MemoryTokenStore extends TokenStore {
  String? token;

  @override
  Future<String?> read() async => token;
  @override
  Future<void> save(String token) async => this.token = token;
  @override
  Future<void> clear() async => token = null;
}

class MemoryJsonStore extends JsonFileStore {
  MemoryJsonStore() : super('memory.json');
  Map<String, Object?>? saved;

  @override
  Future<Map<String, Object?>?> read() async => saved;
  @override
  Future<void> write(Map<String, Object?> json) async =>
      saved = jsonDecode(jsonEncode(json)) as Map<String, Object?>;
  @override
  Future<void> delete() async => saved = null;
}

void main() {
  late SiteCheckServer server;
  late http.Client httpClient;
  late MemoryTokenStore tokens;
  late SiteCheckApi api;

  setUp(() async {
    server = await SiteCheckServer.start(port: 0); // any free port
    httpClient = http.Client();
    tokens = MemoryTokenStore();
    api = HttpSiteCheckApi(
      ApiClient(
        AuthClient(httpClient, tokens), // Chapter 17
        baseUrl: Uri.parse('http://127.0.0.1:${server.port}'),
        retryDelay: Duration.zero,
      ),
    );
  });

  tearDown(() async {
    httpClient.close();
    await server.close();
  });

  Future<void> signIn() async =>
      tokens.save(await api.signIn('ana@example.com', 'inspect'));

  test('a wrong password is refused', () async {
    expect(
      api.signIn('ana@example.com', 'guess'),
      throwsA(
        isA<HttpStatusException>().having((e) => e.statusCode, 'code', 401),
      ),
    );
  });

  test('without a token, the inspections are refused', () async {
    expect(api.fetchInspections(), throwsA(isA<HttpStatusException>()));
  });

  // #docregion server-test
  test('a report sent twice is stored once', () async {
    await signIn();
    final inspections = await api.fetchInspections();
    var inspection = inspections.first;
    for (final item in inspection.items) {
      inspection = inspection.answer(item.id, result: ItemResult.pass);
    }

    await api.submit(inspection);
    await api.submit(inspection); // as if the first answer was lost

    expect(server.reportsReceived, 2);
    final stored = server.inspections[inspection.id]!;
    expect(stored.status, InspectionStatus.submitted);
    expect(stored.answeredCount, 6);
    expect(stored.items, inspection.items);
  });

  test('an expired session forgets the token', () async {
    await signIn();
    server.expireSessions();

    await expectLater(
      api.fetchInspections(),
      throwsA(
        isA<HttpStatusException>().having((e) => e.statusCode, 'code', 401),
      ),
    );
    expect(tokens.token, isNull); // AuthClient cleared it
  });
  // #enddocregion server-test

  test('the repository works offline when the server is gone', () async {
    await signIn();
    final repository = InspectionRepository(
      api,
      InspectionStore(MemoryJsonStore()),
    );
    expect(await repository.load(), isA<Ok<Snapshot>>());
    await server.close();

    final result = await repository.load();

    final snapshot = (result as Ok<Snapshot>).value;
    expect(snapshot.offline, isTrue);
    expect(snapshot.inspections, hasLength(3));
  });
}
