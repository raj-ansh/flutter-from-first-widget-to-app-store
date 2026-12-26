import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:stream_channel/stream_channel.dart';

import '../ch06/product.dart';
import '../ch16/http_repositories.dart';
import '../ch16/order_feed.dart';
import 'ch09_solutions.dart' show PagedCatalogRepository;

// Exercise 16.3 ---------------------------------------------------------

// #docregion reconnecting
/// Opens a channel and returns it once it is ready.
typedef Connect = Future<StreamChannel<dynamic>> Function();

/// A live feed that connects again whenever the connection ends or
/// fails, waiting longer after each failure in a row.
class ReconnectingOrderFeed {
  ReconnectingOrderFeed(
    this._connect, {
    this.firstDelay = const Duration(milliseconds: 200),
    this.maxDelay = const Duration(seconds: 5),
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? ((d) => Future<void>.delayed(d)) {
    unawaited(_run());
  }

  final Connect _connect;
  final Duration firstDelay;
  final Duration maxDelay;

  /// Waits between attempts. Tests pass one that returns at once.
  final Future<void> Function(Duration) _wait;

  final _events = StreamController<OrderEvent>.broadcast();
  StreamChannel<dynamic>? _channel;
  bool _closed = false;

  /// Every event of every connection, in one stream.
  Stream<OrderEvent> get events => _events.stream;

  Future<void> _run() async {
    var delay = firstDelay;
    while (!_closed) {
      try {
        final channel = _channel = await _connect();
        if (_closed) break;
        channel.sink.add(jsonEncode({'type': 'subscribe'})); // every time
        await for (final message in channel.stream) {
          if (_closed) break;
          _events.add(OrderEvent.fromJson(jsonDecode(message as String)));
          // A message proves the connection works: start over at the
          // shortest delay next time.
          delay = firstDelay;
        }
      } on Object {
        // Could not connect, or the connection failed: try again below.
      }
      if (_closed) break;
      await _wait(delay);
      delay = Duration(
        microseconds: min(delay.inMicroseconds * 2, maxDelay.inMicroseconds),
      );
    }
  }

  Future<void> close() async {
    _closed = true;
    // Closing the sink ends a WebSocket and its stream, which ends _run.
    // No need to wait for the server to acknowledge it.
    unawaited(_channel?.sink.close());
    await _events.close();
  }
}
// #enddocregion reconnecting

// Exercise 16.5 ---------------------------------------------------------

// #docregion paged-adapter
/// Lets Chapter 9's paged catalog page load from the server. The page
/// stops when a page comes back short; this adapter also remembers the
/// last page the server named, so it never asks beyond it.
class HttpPagedCatalog implements PagedCatalogRepository {
  HttpPagedCatalog(this._repository);

  final HttpCatalogRepository _repository;
  int? _lastPage;

  @override
  Future<List<Product>> fetchPage(int page, {int pageSize = 12}) async {
    final last = _lastPage;
    if (last != null && page > last) return const [];
    final result = await _repository.fetchPage(page, perPage: pageSize);
    if (result.nextPage == null) _lastPage = page;
    return result.items;
  }
}
// #enddocregion paged-adapter
