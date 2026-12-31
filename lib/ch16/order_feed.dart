import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../ch09/orders.dart' show money;

// #docregion events
/// Messages the server pushes over the WebSocket.
sealed class OrderEvent {
  const OrderEvent();

  static OrderEvent fromJson(Object? json) => switch (json) {
    {
      'type': 'placed',
      'id': final int id,
      'customer': final String customer,
      'total': final int total,
    } =>
      OrderPlaced(id, customer, total),
    {'type': 'status', 'id': final int id, 'status': final String status} =>
      OrderStatusChanged(id, status),
    _ => UnknownEvent(json), // newer servers may send new kinds
  };
}

final class OrderPlaced extends OrderEvent {
  const OrderPlaced(this.id, this.customer, this.totalCents);
  final int id;
  final String customer;
  final int totalCents;
}

final class OrderStatusChanged extends OrderEvent {
  const OrderStatusChanged(this.id, this.status);
  final int id;
  final String status;
}

final class UnknownEvent extends OrderEvent {
  const UnknownEvent(this.json);
  final Object? json;
}
// #enddocregion events

// #docregion feed
/// A live feed of order events. It works with any two-way channel:
/// a WebSocket in the app, an in-memory channel in tests.
class OrderFeed {
  OrderFeed(this._channel);

  final StreamChannel<dynamic> _channel;

  /// Opens a WebSocket, and completes when the connection is ready.
  static Future<OrderFeed> connect(Uri uri) async {
    final channel = WebSocketChannel.connect(uri);
    await channel.ready; // throws if the server cannot be reached
    return OrderFeed(channel);
  }

  /// The events, decoded. Single-subscription: listen once.
  late final Stream<OrderEvent> events = _channel.stream.map(
    (message) => OrderEvent.fromJson(jsonDecode(message as String)),
  );

  /// Asks the server to start sending events.
  void subscribe() => _channel.sink.add(jsonEncode({'type': 'subscribe'}));

  Future<void> close() async => _channel.sink.close();
}
// #enddocregion feed

// #docregion panel
/// Shows the latest event, and the state of the connection.
class LiveOrdersPanel extends StatelessWidget {
  const LiveOrdersPanel({super.key, required this.feed});

  final OrderFeed feed;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<OrderEvent>(
      stream: feed.events, // the same stream object on every build
      builder: (context, snapshot) {
        final text = switch (snapshot) {
          AsyncSnapshot(:final Object error) => 'Connection lost: $error',
          AsyncSnapshot(connectionState: ConnectionState.done) =>
            'Disconnected',
          AsyncSnapshot(data: OrderPlaced(:final id, :final totalCents)) =>
            'New order #$id: ${money(totalCents)}',
          AsyncSnapshot(data: OrderStatusChanged(:final id, :final status)) =>
            'Order #$id is now $status',
          AsyncSnapshot(connectionState: ConnectionState.waiting) =>
            'Waiting for orders...',
          AsyncSnapshot() => 'Listening',
        };
        return ListTile(leading: const Icon(Icons.bolt), title: Text(text));
      },
    );
  }
}
// #enddocregion panel
