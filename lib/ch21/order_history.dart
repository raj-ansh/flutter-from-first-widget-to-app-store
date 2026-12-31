import 'dart:developer' show Timeline;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One past order in the history screen.
class PastOrder {
  const PastOrder({
    required this.id,
    required this.customer,
    required this.placedAt,
    required this.totalCents,
  });

  final int id;
  final String customer;
  final DateTime placedAt;
  final int totalCents;
}

const _customers = [
  'Asha Verma', 'Daniel Okafor', 'Mei Lin', 'Lucas Silva', 'Sara Haddad', //
  'Tom Becker', 'Priya Nair', 'Omar Farouk', 'Elena Rossi', 'Kenji Sato',
];

/// The same [count] orders on every run, newest last.
List<PastOrder> generateOrders(int count) => [
  for (var i = 0; i < count; i++)
    PastOrder(
      id: 10000 + i,
      customer: _customers[(i * 7) % _customers.length],
      placedAt: DateTime.utc(2025, 1, 1).add(Duration(hours: i * 5)),
      totalCents: 500 + (i * 7919) % 50000,
    ),
];

bool _matches(PastOrder order, String query) =>
    query.isEmpty ||
    order.customer.toLowerCase().contains(query.toLowerCase()) ||
    '${order.id}'.contains(query);

/// One row of the history. [format] is created by the caller.
class OrderRow extends StatelessWidget {
  const OrderRow({super.key, required this.order, required this.format});

  final PastOrder order;
  final DateFormat format;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text('#${order.id} ${order.customer}'),
    subtitle: Text(format.format(order.placedAt)),
    trailing: Text(
      NumberFormat.simpleCurrency(name: 'USD').format(order.totalCents / 100),
    ),
  );
}

// #docregion slow
/// Every keystroke sorts, filters and builds all rows again.
class SlowOrderHistory extends StatefulWidget {
  const SlowOrderHistory({super.key, required this.orders});

  final List<PastOrder> orders;

  @override
  State<SlowOrderHistory> createState() => _SlowOrderHistoryState();
}

class _SlowOrderHistoryState extends State<SlowOrderHistory> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    // Work in build: runs on every rebuild, not only when data changes.
    final visible =
        widget.orders.where((order) => _matches(order, _query)).toList()
          ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
    return Column(
      children: [
        TextField(onChanged: (text) => setState(() => _query = text)),
        Expanded(
          // A Column builds every row, visible or not.
          child: SingleChildScrollView(
            child: Column(
              children: [
                for (final order in visible)
                  OrderRow(order: order, format: DateFormat.yMMMd()),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
// #enddocregion slow

// #docregion fast
/// Sorts once, filters only when the query changes, builds only the
/// rows on screen.
class FastOrderHistory extends StatefulWidget {
  const FastOrderHistory({super.key, required this.orders});

  final List<PastOrder> orders;

  @override
  State<FastOrderHistory> createState() => _FastOrderHistoryState();
}

class _FastOrderHistoryState extends State<FastOrderHistory> {
  static final _format = DateFormat.yMMMd(); // one formatter for all rows
  late final List<PastOrder> _sorted = [...widget.orders]
    ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
  late List<PastOrder> _visible = _sorted;

  void _filter(String query) {
    // The block shows up by name in the DevTools timeline.
    final visible = Timeline.timeSync(
      'filter orders',
      () => _sorted.where((order) => _matches(order, query)).toList(),
    );
    setState(() => _visible = visible);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(onChanged: _filter),
        Expanded(
          child: ListView.builder(
            itemCount: _visible.length,
            itemExtent: 72, // fixed height: no measuring while scrolling
            itemBuilder: (context, index) =>
                OrderRow(order: _visible[index], format: _format),
          ),
        ),
      ],
    );
  }
}
// #enddocregion fast

// #docregion thumbnail
/// Decodes the photo at the size it is shown, not at full size.
class StoreThumbnail extends StatelessWidget {
  const StoreThumbnail({super.key, this.width = 120});

  final double width;

  @override
  Widget build(BuildContext context) {
    final pixels = (width * MediaQuery.devicePixelRatioOf(context)).round();
    return Image.asset(
      'assets/images/store_map.png', // 1200 × 800 pixels
      width: width,
      cacheWidth: pixels, // decode at 360 pixels wide on a 3x screen
    );
  }
}
// #enddocregion thumbnail

/// The catalog entry: the same 5,000 orders in the slow and fast list.
class OrderHistoryDemo extends StatefulWidget {
  const OrderHistoryDemo({super.key});

  @override
  State<OrderHistoryDemo> createState() => _OrderHistoryDemoState();
}

class _OrderHistoryDemoState extends State<OrderHistoryDemo> {
  final _orders = generateOrders(5000);
  bool _fast = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order history'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Slow')),
                ButtonSegment(value: true, label: Text('Fast')),
              ],
              selected: {_fast},
              onSelectionChanged: (value) =>
                  setState(() => _fast = value.single),
            ),
          ),
        ],
      ),
      body: _fast
          ? FastOrderHistory(key: const ValueKey('fast'), orders: _orders)
          : SlowOrderHistory(key: const ValueKey('slow'), orders: _orders),
    );
  }
}
