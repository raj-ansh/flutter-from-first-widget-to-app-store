import 'dart:async';
import 'dart:convert';

import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/ch08/registration_page.dart' show Registration;
import 'package:fcr_code/ch15/data/order_repository.dart';
import 'package:fcr_code/ch15/data/result.dart';
import 'package:fcr_code/ch16/api_client.dart';
import 'package:fcr_code/ch16/api_exception.dart';
import 'package:fcr_code/ch16/feeds_and_pages.dart';
import 'package:fcr_code/ch16/http_repositories.dart';
import 'package:fcr_code/ch16/order_feed.dart';
import 'package:fcr_code/ch16/product_detail.dart';
import 'package:fcr_code/ch16/product_dto.dart';
import 'package:fcr_code/ch16/product_search.dart';
import 'package:fcr_code/ch16/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_channel/stream_channel.dart';

final base = Uri.parse('https://api.example.com/v1');

ApiClient clientFor(MockClientHandler handler) => ApiClient(
  MockClient(handler),
  baseUrl: base,
  timeout: const Duration(milliseconds: 50),
  retryDelay: Duration.zero,
);

http.Response json(Object? body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

const earbudsJson = {
  'id': 'p1',
  'name': 'Wireless Earbuds',
  'price_cents': 4999,
  'image_url': 'https://example.com/earbuds.png',
  'category': 'Audio',
};

void main() {
  group('ApiClient', () {
    // #docregion mock-client
    test('builds the URL and sends JSON headers', () async {
      late http.Request sent;
      final client = clientFor((request) async {
        sent = request;
        return json([]);
      });

      await client.getJson('/products', query: {'q': 'ear buds'});

      expect(sent.url.toString(), '$base/products?q=ear+buds');
      expect(sent.headers['Accept'], 'application/json');
    });

    test('retries a GET after a 503, then succeeds', () async {
      var calls = 0;
      final client = clientFor((request) async {
        calls++;
        return calls == 1 ? json({'error': 'busy'}, 503) : json([1, 2]);
      });

      expect(await client.getJson('/orders'), [1, 2]);
      expect(calls, 2);
    });
    // #enddocregion mock-client

    test('does not retry a 404', () async {
      var calls = 0;
      final client = clientFor((request) async {
        calls++;
        return json({'error': 'not found'}, 404);
      });

      await expectLater(
        client.getJson('/products/nope'),
        throwsA(
          isA<HttpStatusException>().having((e) => e.statusCode, 'code', 404),
        ),
      );
      expect(calls, 1);
    });

    test('gives up after three attempts', () async {
      var calls = 0;
      final client = clientFor((request) async {
        calls++;
        return json(null, 500);
      });

      await expectLater(
        client.getJson('/orders'),
        throwsA(isA<HttpStatusException>()),
      );
      expect(calls, 3);
    });

    test('sends a POST only once, even after a 503', () async {
      var calls = 0;
      final client = clientFor((request) async {
        calls++;
        return json(null, 503);
      });

      await expectLater(
        client.postJson('/users', {'name': 'Ada'}),
        throwsA(isA<HttpStatusException>()),
      );
      expect(calls, 1);
    });

    // #docregion utf8-test
    test('decodes UTF-8 even without a JSON content type', () async {
      final response = http.Response.bytes(utf8.encode('["Café"]'), 200);
      expect(response.body, isNot('["Café"]')); // Latin-1: "CafÃ©"

      final client = clientFor((request) async => response);
      expect(await client.getJson('/x'), ['Café']);
    });
    // #enddocregion utf8-test

    test('turns invalid JSON into BadResponseException', () async {
      final client = clientFor((request) async => http.Response('<h1>', 200));
      await expectLater(
        client.getJson('/x'),
        throwsA(isA<BadResponseException>()),
      );
    });

    test('turns a connection failure into NetworkException', () async {
      final client = clientFor(
        (request) async => throw http.ClientException('refused'),
      );
      final call = client.getJson('/x');
      await expectLater(call, throwsA(isA<NetworkException>()));
    });

    test('turns a slow server into ApiTimeoutException', () async {
      final never = Completer<http.Response>();
      final client = clientFor((request) => never.future);
      await expectLater(
        client.getJson('/x'),
        throwsA(isA<ApiTimeoutException>()),
      );
    });

    test('has a message for every failure', () {
      expect(
        userMessage(const HttpStatusException(503)),
        'The server has a problem. Try again in a moment.',
      );
      expect(
        userMessage(const HttpStatusException(401)),
        'Please sign in again.',
      );
      expect(
        userMessage(const HttpStatusException(400)),
        'The request was refused.',
      );
    });
  });

  group('JSON', () {
    test('ProductDto reads and writes snake_case keys', () {
      final dto = ProductDto.fromJson(earbudsJson);
      expect(dto.priceCents, 4999);
      expect(dto.inStock, isTrue); // the default
      expect(dto.toJson(), containsPair('price_cents', 4999));
      expect(dto.toProduct().formattedPrice, r'$49.99');
    });

    // #docregion checked-test
    test('a wrong field is reported by name', () async {
      final client = clientFor(
        (request) async => json({...earbudsJson, 'price_cents': '49.99'}),
      );
      final repository = HttpCatalogRepository(client);

      await expectLater(
        repository.fetchProduct('p1'),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.details,
            'details',
            contains('"price_cents"'),
          ),
        ),
      );
    });
    // #enddocregion checked-test

    test('User round-trips through JSON and rejects bad data', () {
      final user = User.fromJson({
        'id': 7,
        'name': 'Ada',
        'email': 'ada@example.com',
        'created_at': '2026-03-01T10:00:00Z',
      });
      expect(user.createdAt, DateTime.utc(2026, 3, 1, 10));
      expect(User.fromJson(user.toJson()).email, 'ada@example.com');
      expect(
        () => User.fromJson({'id': '7', 'name': 'Ada'}),
        throwsFormatException,
      );
    });

    test('UserApi.register posts the form and reads the user', () async {
      late Map<String, Object?> body;
      final client = clientFor((request) async {
        body = jsonDecode(request.body) as Map<String, Object?>;
        return json({
          'id': 1,
          'name': body['name'],
          'email': body['email'],
          'created_at': '2026-03-01T10:00:00Z',
        }, 201);
      });

      final user = await UserApi(client).register(
        Registration(
          name: 'Ada',
          email: 'ada@example.com',
          phone: null,
          country: 'IN',
          birthDate: DateTime(2001, 2, 3),
          newsletter: true,
        ),
      );

      expect(user.id, 1);
      expect(body['birth_date'], '2001-02-03');
      expect(body['phone'], isNull);
    });
  });

  group('repositories', () {
    test('HttpCatalogRepository searches with ?q=', () async {
      final client = clientFor((request) async {
        expect(request.url.queryParameters['q'], 'ear');
        return json([earbudsJson]);
      });

      final found = await HttpCatalogRepository(client).search('ear');
      expect(found.single.name, 'Wireless Earbuds');
    });

    test('HttpOrdersApi sends a PATCH with the new status', () async {
      late http.Request sent;
      final client = clientFor((request) async {
        sent = request;
        return http.Response('', 204);
      });

      await HttpOrdersApi(client).updateStatus(1042, 'shipped');

      expect(sent.method, 'PATCH');
      expect(sent.url.path, '/v1/orders/1042');
      expect(jsonDecode(sent.body), {'status': 'shipped'});
    });

    // #docregion chapter15-test
    test('Chapter 15 repository works over HTTP unchanged', () async {
      final client = clientFor(
        (request) async => json([
          {'id': 1, 'customer': 'Ada', 'total': 999, 'status': 'open'},
        ]),
      );
      final repository = ApiOrderRepository(HttpOrdersApi(client));

      final result = await repository.fetchOrders();

      expect(result, isA<Ok<Object?>>());
    });
    // #enddocregion chapter15-test

    test('a server error becomes an Err value', () async {
      final client = clientFor((request) async => json(null, 500));
      final repository = ApiOrderRepository(HttpOrdersApi(client));

      final result = await repository.fetchOrders();

      expect(
        result,
        isA<Err<Object?>>().having(
          (e) => e.error,
          'error',
          isA<HttpStatusException>(),
        ),
      );
    });
  });

  group('async UI', () {
    final earbuds = sampleProducts[0];
    final keyboard = sampleProducts[1];

    Widget app(Widget home) => MaterialApp(home: home);

    // #docregion search-test
    testWidgets('search waits until typing stops', (tester) async {
      final queries = <String>[];
      await tester.pumpWidget(
        app(
          ProductSearchPage(
            search: (q) async {
              queries.add(q);
              return [earbuds];
            },
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'ea');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'ear ');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(); // let the result arrive

      expect(queries, ['ear']); // one request, trimmed
      expect(find.text('Wireless Earbuds'), findsOneWidget);
    });

    testWidgets('an old answer never replaces a newer one', (tester) async {
      final answers = <String, Completer<List<Product>>>{};
      await tester.pumpWidget(
        app(
          ProductSearchPage(search: (q) => (answers[q] = Completer()).future),
        ),
      );
      final field = find.byType(TextField);
      const wait = Duration(milliseconds: 300);

      await tester.enterText(field, 'ear');
      await tester.pump(wait);
      await tester.enterText(field, 'key');
      await tester.pump(wait);

      answers['key']!.complete([keyboard]);
      await tester.pump();
      answers['ear']!.complete([earbuds]); // the slow, stale answer
      await tester.pump();

      expect(find.text('Mechanical Keyboard'), findsOneWidget);
      expect(find.text('Wireless Earbuds'), findsNothing);
    });
    // #enddocregion search-test

    testWidgets('a failed search shows a friendly message', (tester) async {
      await tester.pumpWidget(
        app(
          ProductSearchPage(
            search: (q) async => throw const NetworkException('offline'),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'ear');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(
        find.text('No connection. Check your network and try again.'),
        findsOneWidget,
      );
    });

    // #docregion detail-test
    testWidgets('detail loads once, and Retry loads again', (tester) async {
      var calls = 0;
      Future<Product> load(String id) async {
        calls++;
        if (calls == 1) throw const ApiTimeoutException();
        return earbuds;
      }

      final page = app(ProductDetailPage(productId: 'p1', load: load));
      await tester.pumpWidget(page);
      await tester.pump();
      await tester.pumpWidget(page); // a rebuild must not load again
      expect(calls, 1);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump(); // waiting: spinner
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump();

      expect(calls, 2);
      expect(find.text('Wireless Earbuds'), findsOneWidget);
    });
    // #enddocregion detail-test
  });

  group('OrderFeed', () {
    // #docregion feed-test
    test('subscribes, then decodes the server events', () async {
      final channel = StreamChannelController<dynamic>();
      final feed = OrderFeed(channel.local);
      final server = channel.foreign;

      feed.subscribe();
      expect(await server.stream.first, '{"type":"subscribe"}');

      server.sink
        ..add('{"type":"placed","id":7,"customer":"Ada","total":999}')
        ..add('{"type":"status","id":7,"status":"shipped"}')
        ..add('{"type":"refund","id":7}');
      unawaited(server.sink.close()); // completes once the app listens

      await expectLater(
        feed.events,
        emitsInOrder([
          isA<OrderPlaced>().having((e) => e.totalCents, 'total', 999),
          isA<OrderStatusChanged>().having((e) => e.status, 's', 'shipped'),
          isA<UnknownEvent>(),
          emitsDone,
        ]),
      );
    });
    // #enddocregion feed-test

    test('the events stream can be listened to only once', () {
      final channel = StreamChannelController<dynamic>();
      final feed = OrderFeed(channel.local);
      feed.events.listen((_) {});

      expect(
        () => feed.events.listen((_) {}),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            'Stream has already been listened to.',
          ),
        ),
      );
    });

    testWidgets('LiveOrdersPanel follows the connection', (tester) async {
      final channel = StreamChannelController<dynamic>();
      final feed = OrderFeed(channel.local);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: LiveOrdersPanel(feed: feed)),
        ),
      );
      expect(find.text('Waiting for orders...'), findsOneWidget);

      channel.foreign.sink.add(
        '{"type":"placed","id":2001,"customer":"Ada","total":1999}',
      );
      await tester.pump();
      expect(find.text(r'New order #2001: $19.99'), findsOneWidget);

      await channel.foreign.sink.close();
      await tester.pump();
      expect(find.text('Disconnected'), findsOneWidget);
    });
  });

  group('XML and HTML', () {
    // #docregion rss-test
    test('parseRss reads items and skips incomplete ones', () {
      const rss = '''<?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0"><channel>
          <title>New in the shop</title>
          <item>
            <title>Desk Lamp &amp; Charger</title>
            <link>https://shop.example.com/p/lamp</link>
            <pubDate>Tue, 03 Nov 2026 09:30:00 GMT</pubDate>
          </item>
          <item><title>No link, skipped</title></item>
        </channel></rss>''';

      final items = parseRss(rss);

      expect(items.single.title, 'Desk Lamp & Charger');
      expect(items.single.published, DateTime.utc(2026, 11, 3, 9, 30));
    });
    // #enddocregion rss-test

    test('parseRss rejects a document that is not XML', () {
      expect(() => parseRss('{"items": []}'), throwsFormatException);
    });

    test('ordersToXml escapes text', () {
      final xml = ordersToXml([
        {'id': 1, 'customer': 'Smith & Sons', 'total': 999},
      ]);
      expect(xml, contains('<order id="1">'));
      expect(xml, contains('<customer>Smith &amp; Sons</customer>'));
    });

    test('summarizePage repairs markup and resolves links', () {
      const page = '''
        <html><head><title> Summer Sale </title>
        <meta name="description" content="Up to 50% off">
        <body><p>Unclosed <b>tags
        <a href="/sale/audio">Audio</a>
        <a href="https://other.example.com/">Partner</a>''';

      final summary = summarizePage(
        page,
        Uri.parse('https://shop.example.com/news/'),
      );

      expect(summary.title, 'Summer Sale');
      expect(summary.description, 'Up to 50% off');
      expect(summary.links.map((u) => '$u'), [
        'https://shop.example.com/sale/audio',
        'https://other.example.com/',
      ]);
    });
  });
}
