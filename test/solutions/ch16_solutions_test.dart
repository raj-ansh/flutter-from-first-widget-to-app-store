import 'dart:convert';

import 'package:fcr_code/ch16/api_client.dart';
import 'package:fcr_code/ch16/api_exception.dart';
import 'package:fcr_code/ch16/http_repositories.dart';
import 'package:fcr_code/ch16/order_feed.dart';
import 'package:fcr_code/solutions/ch09_solutions.dart' show PagedCatalogPage;
import 'package:fcr_code/solutions/ch16_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_channel/stream_channel.dart';

ApiClient clientFor(MockClient mock) => ApiClient(
  mock,
  baseUrl: Uri.parse('https://shop.example.com/api'),
  retryDelay: Duration.zero,
);

void main() {
  group('Exercise 16.1', () {
    // #docregion delete-test
    test('a failed DELETE is retried', () async {
      final calls = <String>[];
      final client = clientFor(
        MockClient((request) async {
          calls.add('${request.method} ${request.url.path}');
          return http.Response('', calls.length == 1 ? 503 : 204);
        }),
      );
      await client.deleteJson('/orders/1042');
      expect(calls, ['DELETE /api/orders/1042', 'DELETE /api/orders/1042']);
    });

    test('404 after a lost answer counts as deleted', () async {
      var calls = 0;
      final client = clientFor(
        MockClient((request) async {
          // The first attempt deletes the order, but its answer is lost.
          if (++calls == 1) throw http.ClientException('connection reset');
          return http.Response('{"error": "Not found"}', 404);
        }),
      );
      await client.deleteJson('/orders/1042'); // completes normally
      expect(calls, 2);
    });

    test('a refused DELETE is not retried', () async {
      var calls = 0;
      final client = clientFor(
        MockClient((request) async {
          calls++;
          return http.Response('{"error": "Order already shipped"}', 409);
        }),
      );
      await expectLater(
        client.deleteJson('/orders/1042'),
        throwsA(isA<HttpStatusException>()),
      );
      expect(calls, 1);
    });
    // #enddocregion delete-test
  });

  group('Exercise 16.3', () {
    late List<StreamChannelController<dynamic>> connections;
    late List<Duration> waits;
    late int failures; // connection attempts that fail before one works

    ReconnectingOrderFeed start() {
      connections = [];
      waits = [];
      return ReconnectingOrderFeed(() async {
        if (failures > 0) {
          failures--;
          throw Exception('unreachable');
        }
        final connection = StreamChannelController<dynamic>();
        connections.add(connection);
        return connection.local;
      }, wait: (delay) async => waits.add(delay));
    }

    String placed(int id) =>
        jsonEncode({'type': 'placed', 'id': id, 'customer': 'A', 'total': 1});

    // #docregion reconnect-test
    test('reconnects and subscribes again when the stream ends', () async {
      failures = 0;
      final feed = start();
      final ids = <int>[];
      feed.events.listen((e) => ids.add((e as OrderPlaced).id));
      final subscribe = jsonEncode({'type': 'subscribe'});

      await pumpEventQueue();
      final first = connections.single.foreign;
      expect(await first.stream.first, subscribe);
      first.sink.add(placed(1));
      await first.sink.close(); // the server goes away
      await pumpEventQueue();

      expect(waits, [const Duration(milliseconds: 200)]);
      final second = connections.last.foreign;
      expect(connections, hasLength(2));
      expect(await second.stream.first, subscribe);
      second.sink.add(placed(2));
      await pumpEventQueue();
      expect(ids, [1, 2]); // one stream across both connections
      await feed.close();
    });

    test('waits twice as long after each failure, at most 5 s', () async {
      failures = 7;
      final feed = start();
      await pumpEventQueue();
      expect(waits.map((d) => d.inMilliseconds), [
        200, 400, 800, 1600, 3200, 5000, 5000, //
      ]);
      expect(connections, hasLength(1)); // the eighth attempt worked
      await feed.close();
    });
    // #enddocregion reconnect-test

    test('a message resets the delay', () async {
      failures = 2;
      final feed = start();
      await pumpEventQueue();
      final connection = connections.single.foreign;
      connection.sink.add(placed(1));
      await connection.sink.close();
      await pumpEventQueue();
      expect(waits.map((d) => d.inMilliseconds), [200, 400, 200]);
      await feed.close();
    });
  });

  group('Exercise 16.5', () {
    // #docregion paged-widget-test
    testWidgets('the page never asks beyond the last page', (tester) async {
      final requested = <String>[];
      final products = [
        for (var i = 0; i < 24; i++)
          {
            'id': 'p$i',
            'name': 'Product ${i + 1}',
            'price_cents': 999,
            'image_url': '',
            'rating': 4.0,
            'review_count': 1,
            'in_stock': true,
            'category': 'Audio',
          },
      ];
      final mock = MockClient((request) async {
        final query = request.url.queryParameters;
        requested.add('page ${query['page']} of ${query['per_page']}');
        final page = int.parse(query['page']!);
        final size = int.parse(query['per_page']!);
        final start = (page - 1) * size;
        return http.Response(
          jsonEncode({
            'items': products.skip(start).take(size).toList(),
            'next_page': start + size < products.length ? page + 1 : null,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      tester.view.physicalSize = const Size(800, 3000); // all fits
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final catalog = HttpPagedCatalog(HttpCatalogRepository(clientFor(mock)));
      await tester.pumpWidget(
        MaterialApp(home: PagedCatalogPage(repository: catalog)),
      );
      await tester.pumpAndSettle();

      // Page 2 was full, so the page asked for page 3, but the server
      // had said that page 2 was the last: no request was sent.
      expect(requested, ['page 1 of 12', 'page 2 of 12']);
      expect(find.text('Product 24'), findsOneWidget);
    });
    // #enddocregion paged-widget-test
  });
}
