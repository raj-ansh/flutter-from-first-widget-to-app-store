// Runs the Chapter 16 code against the real local server in
// tool/api_server.dart. Only plain test() is used here: testWidgets
// installs a fake HTTP layer that answers every request with 400.
import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/ch08/registration_page.dart' show Registration;
import 'package:fcr_code/ch15/data/order_repository.dart';
import 'package:fcr_code/ch15/data/result.dart';
import 'package:fcr_code/ch15/domain/order.dart';
import 'package:fcr_code/ch16/api_client.dart';
import 'package:fcr_code/ch16/api_exception.dart';
import 'package:fcr_code/ch16/http_repositories.dart';
import 'package:fcr_code/ch16/order_feed.dart';
import 'package:fcr_code/ch16/tcp_client.dart';
import 'package:fcr_code/ch16/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../tool/api_server.dart';

void main() {
  late ApiServer server;
  late http.Client httpClient;
  late ApiClient client;

  setUp(() async {
    server = await ApiServer.start(
      port: 0, // any free port
      eventInterval: const Duration(milliseconds: 20),
    );
    httpClient = http.Client();
    client = ApiClient(
      httpClient,
      baseUrl: Uri.parse('http://127.0.0.1:${server.port}'),
      retryDelay: Duration.zero,
    );
  });

  tearDown(() async {
    httpClient.close();
    await server.close();
  });

  // #docregion server-test
  test('the catalog comes from the server', () async {
    final repository = HttpCatalogRepository(client);

    final all = await repository.fetchProducts();
    expect(all, hasLength(sampleProducts.length));
    expect((await repository.search('ear')).single.id, 'p1');
    expect((await repository.fetchProduct('p2')).name, 'Mechanical Keyboard');
  });
  // #enddocregion server-test

  test('a missing product is a 404', () async {
    await expectLater(
      HttpCatalogRepository(client).fetchProduct('nope'),
      throwsA(
        isA<HttpStatusException>().having((e) => e.statusCode, 'code', 404),
      ),
    );
  });

  test('two 503 answers are retried away', () async {
    server.failNext = 2;
    final products = await HttpCatalogRepository(client).fetchProducts();
    expect(products, isNotEmpty);
  });

  test('registration creates a user', () async {
    final user = await UserApi(client).register(
      Registration(
        name: 'Ada',
        email: 'ada@example.com',
        phone: '+91 98765 43210',
        country: 'IN',
        birthDate: DateTime(2001, 2, 3),
        newsletter: false,
      ),
    );
    expect(user, isA<User>().having((u) => u.id, 'id', 1));
  });

  test('shipping an order reaches the live feed', () async {
    final repository = ApiOrderRepository(HttpOrdersApi(client));
    final feed = await OrderFeed.connect(
      Uri.parse('ws://127.0.0.1:${server.port}/orders/live'),
    );
    final events = feed.events.asBroadcastStream();

    final orders = switch (await repository.fetchOrders()) {
      Ok(:final value) => value,
      Err(:final error) => fail('$error'),
    };
    expect(orders, hasLength(4));

    final status = events.firstWhere((e) => e is OrderStatusChanged);
    final result = await repository.updateStatus(
      orders.first,
      OrderStatus.shipped,
    );
    expect(result, isA<Ok<Order>>());
    expect(
      await status,
      isA<OrderStatusChanged>().having((e) => e.id, 'id', 1042),
    );

    feed.subscribe(); // now the server sends new orders as well
    expect(await events.firstWhere((e) => e is OrderPlaced), isNotNull);
    await feed.close();
  });

  test('a stopped server is a NetworkException', () async {
    final port = server.port;
    await server.close();
    server = await ApiServer.start(port: 0); // for tearDown
    final offline = ApiClient(
      httpClient,
      baseUrl: Uri.parse('http://127.0.0.1:$port'),
      retryDelay: Duration.zero,
    );

    await expectLater(
      offline.getJson('/products'),
      throwsA(isA<NetworkException>()),
    );
  });

  test('browsers may call the server (CORS preflight)', () async {
    final url = Uri.parse('http://127.0.0.1:${server.port}/orders/1042');
    final response = await httpClient.send(http.Request('OPTIONS', url));

    expect(response.statusCode, 204);
    expect(response.headers['access-control-allow-origin'], '*');
    expect(response.headers['access-control-allow-methods'], contains('PATCH'));
  });

  test('a raw TCP socket gets one line back', () async {
    final reply = await sendLine('127.0.0.1', server.echoPort, 'ping');
    expect(reply, 'echo: ping');
  });
}
