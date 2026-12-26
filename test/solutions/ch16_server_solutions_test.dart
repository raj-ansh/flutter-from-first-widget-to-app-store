// Runs against the real local server, like test/ch16_server_test.dart.
import 'package:fcr_code/ch16/api_client.dart';
import 'package:fcr_code/ch16/api_exception.dart';
import 'package:fcr_code/ch16/http_repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../tool/api_server.dart';

void main() {
  late ApiServer server;
  late http.Client httpClient;
  late HttpCatalogRepository catalog;

  setUp(() async {
    server = await ApiServer.start(port: 0);
    httpClient = http.Client();
    catalog = HttpCatalogRepository(
      ApiClient(
        httpClient,
        baseUrl: Uri.parse('http://127.0.0.1:${server.port}'),
        retryDelay: Duration.zero,
      ),
    );
  });

  tearDown(() async {
    httpClient.close();
    await server.close();
  });

  // #docregion server-page-test
  test('the server sends the catalog in pages', () async {
    final first = await catalog.fetchPage(1, perPage: 4);
    expect(first.items.map((p) => p.id), ['p1', 'p2', 'p3', 'p4']);
    expect(first.nextPage, 2);

    final second = await catalog.fetchPage(2, perPage: 4);
    expect(second.items.map((p) => p.id), ['p5', 'p6']);
    expect(second.nextPage, isNull); // the last page

    // Without page, the route answers as before: the whole list.
    expect(await catalog.fetchProducts(), hasLength(6));
  });

  test('a page number below 1 is refused', () async {
    await expectLater(
      catalog.fetchPage(0),
      throwsA(
        isA<HttpStatusException>().having((e) => e.statusCode, 'code', 400),
      ),
    );
  });
  // #enddocregion server-page-test
}
