/// A small shop server for Chapter 16, written with dart:io only.
///
///     dart run tool/api_server.dart          # listens on port 8080
///     dart run tool/api_server.dart 9000     # another port
///
/// Routes:
///   GET   /products            all products (?q=text to search)
///   GET   /products?page=1&per_page=20
///                              {"items": [...], "next_page": 2 or null}
///   GET   /products/{id}       one product, or 404
///   GET   /orders              all orders
///   PATCH /orders/{id}         {"status": "shipped"}, then 204
///   POST  /users               {"name": ..., "email": ...}, then 201
///   GET   /orders/live         WebSocket: send {"type":"subscribe"}
///
/// It also starts a line-based TCP echo server on the next port.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fcr_code/ch06/product.dart';

class ApiServer {
  ApiServer._(this._http, this._echo, this.eventInterval);

  final HttpServer _http;
  final ServerSocket _echo;
  final Duration eventInterval;
  final _sockets = <WebSocket>{};
  final _timers = <Timer>{};
  int _nextUserId = 1;
  int _nextOrderId = 2000;

  /// The next [failNext] requests answer 503, to show retries.
  int failNext = 0;

  int get port => _http.port;
  int get echoPort => _echo.port;

  final _orders = <Map<String, Object?>>[
    {'id': 1042, 'customer': 'Ada Byron', 'total': 4999, 'status': 'open'},
    {'id': 1043, 'customer': 'Grace Lee', 'total': 12950, 'status': 'open'},
    {'id': 1044, 'customer': 'Alan Kay', 'total': 3599, 'status': 'shipped'},
    {'id': 1045, 'customer': 'Edsger Wu', 'total': 8900, 'status': 'open'},
  ];

  /// Starts the server. Port 0 picks a free port, which tests use.
  static Future<ApiServer> start({
    int port = 8080,
    Duration eventInterval = const Duration(seconds: 3),
  }) async {
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    final echo = await ServerSocket.bind(
      InternetAddress.loopbackIPv4,
      port == 0 ? 0 : port + 1,
    );
    final server = ApiServer._(http, echo, eventInterval);
    http.listen(server._handle);
    echo.listen(_echoLines);
    return server;
  }

  Future<void> close() async {
    for (final timer in _timers) {
      timer.cancel();
    }
    for (final socket in _sockets.toList()) {
      await socket.close();
    }
    await _echo.close();
    await _http.close(force: true);
  }

  Future<void> _handle(HttpRequest request) async {
    try {
      await _route(request);
    } on FormatException {
      await _send(request, 400, {'error': 'Invalid JSON'});
    }
  }

  // #docregion server
  Future<void> _route(HttpRequest request) {
    final path = request.uri.pathSegments;
    _allowBrowsers(request.response);
    if (request.method == 'OPTIONS') return _send(request, 204, null);
    if (path case ['orders', 'live']) return _live(request);
    if (failNext > 0) {
      failNext--;
      return _send(request, 503, {'error': 'Try again later'});
    }
    switch ((request.method, path)) {
      case ('GET', ['products']):
        final q = request.uri.queryParameters['q']?.toLowerCase() ?? '';
        final found = sampleProducts.where(
          (p) => p.name.toLowerCase().contains(q),
        );
        // #enddocregion server
        if (request.uri.queryParameters.containsKey('page')) {
          return _sendPage(request, found.toList());
        }
        // #docregion server
        return _send(request, 200, [for (final p in found) _json(p)]);
      case ('GET', ['products', final id]):
        final match = sampleProducts.where((p) => p.id == id);
        if (match.isEmpty) return _notFound(request);
        return _send(request, 200, _json(match.first));
      case ('GET', ['orders']):
        return _send(request, 200, _orders);
      case ('PATCH', ['orders', final id]):
        return _patchOrder(request, int.tryParse(id));
      case ('POST', ['users']):
        return _createUser(request);
      default:
        return _notFound(request);
    }
  }
  // #enddocregion server

  Future<void> _patchOrder(HttpRequest request, int? id) async {
    final body = await _body(request);
    final order = _orders.where((o) => o['id'] == id).firstOrNull;
    if (order == null) return _notFound(request);
    if (body case {'status': final String status}) {
      order['status'] = status;
      _broadcast({'type': 'status', 'id': id, 'status': status});
      return _send(request, 204, null);
    }
    return _send(request, 400, {'error': 'status is required'});
  }

  Future<void> _createUser(HttpRequest request) async {
    final body = await _body(request);
    if (body case {'name': final String name, 'email': final String email}) {
      return _send(request, 201, {
        'id': _nextUserId++,
        'name': name,
        'email': email,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    }
    return _send(request, 400, {'error': 'name and email are required'});
  }

  Future<void> _live(HttpRequest request) async {
    if (!WebSocketTransformer.isUpgradeRequest(request)) {
      return _send(request, 400, {'error': 'WebSocket only'});
    }
    final socket = await WebSocketTransformer.upgrade(request);
    _sockets.add(socket);
    Timer? timer;
    socket.listen(
      (message) {
        if (_decodeOrNull(message) case {'type': 'subscribe'}) {
          timer ??= Timer.periodic(eventInterval, (_) => _placeOrder());
          _timers.add(timer!);
        }
      },
      onDone: () {
        timer?.cancel();
        _sockets.remove(socket);
      },
    );
  }

  void _placeOrder() {
    final order = {
      'id': _nextOrderId++,
      'customer': 'Walk-in customer',
      'total': 1999 + _nextOrderId % 7 * 1000,
      'status': 'open',
    };
    _orders.add(order);
    _broadcast({'type': 'placed', ...order});
  }

  void _broadcast(Map<String, Object?> event) {
    final text = jsonEncode(event);
    for (final socket in _sockets) {
      socket.add(text);
    }
  }

  static Object? _decodeOrNull(Object? message) {
    if (message is! String) return null;
    try {
      return jsonDecode(message);
    } on FormatException {
      return null; // ignore messages that are not JSON
    }
  }

  /// Lets a Flutter web app on another port call this server (CORS).
  static void _allowBrowsers(HttpResponse response) {
    response.headers
      ..set('Access-Control-Allow-Origin', '*')
      ..set('Access-Control-Allow-Methods', 'GET, POST, PATCH, OPTIONS')
      ..set('Access-Control-Allow-Headers', 'Accept, Content-Type');
  }

  // #docregion server-page
  /// Appendix E, Exercise 16.5: one page of [products].
  static Future<void> _sendPage(HttpRequest request, List<Product> all) {
    final query = request.uri.queryParameters;
    final page = int.tryParse(query['page']!);
    final perPage = int.tryParse(query['per_page'] ?? '20');
    if (page == null || page < 1 || perPage == null || perPage < 1) {
      return _send(request, 400, {'error': 'Bad page or per_page'});
    }
    final size = perPage.clamp(1, 100); // never more than 100 at once
    final start = (page - 1) * size;
    final items = all.skip(start).take(size);
    final hasMore = start + size < all.length;
    return _send(request, 200, {
      'items': [for (final p in items) _json(p)],
      'next_page': hasMore ? page + 1 : null,
    });
  }
  // #enddocregion server-page

  static Future<Object?> _body(HttpRequest request) async {
    final text = await utf8.decoder.bind(request).join();
    return text.isEmpty ? null : jsonDecode(text);
  }

  static Future<void> _notFound(HttpRequest request) =>
      _send(request, 404, {'error': 'Not found: ${request.uri.path}'});

  static Future<void> _send(
    HttpRequest request,
    int status,
    Object? body,
  ) async {
    final response = request.response..statusCode = status;
    if (body != null) {
      response.headers.contentType = ContentType.json; // charset=utf-8
      response.write(jsonEncode(body));
    }
    await response.close();
  }

  static Map<String, Object?> _json(Product p) => {
    'id': p.id,
    'name': p.name,
    'price_cents': p.priceCents,
    'image_url': p.imageUrl,
    'rating': p.rating,
    'review_count': p.reviewCount,
    'in_stock': p.inStock,
    'category': p.category,
  };

  static void _echoLines(Socket client) {
    utf8.decoder
        .bind(client)
        .transform(const LineSplitter())
        .listen(
          (line) => client.write('echo: $line\n'),
          onError: (Object _) => client.destroy(),
          onDone: client.destroy,
        );
  }
}

Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8080 : int.parse(args.first);
  final server = await ApiServer.start(port: port);
  stdout
    ..writeln('Shop API on http://localhost:${server.port}')
    ..writeln('TCP echo on localhost:${server.echoPort}')
    ..writeln('Press Ctrl+C to stop.');
  await ProcessSignal.sigint.watch().first;
  await server.close();
}
