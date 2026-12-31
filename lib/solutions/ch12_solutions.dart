import 'package:material_ui/material_ui.dart';

import '../ch09/orders.dart';

// Exercise 12.3 ---------------------------------------------------------

/// The order board of Chapter 12, with a drag handle on every card:
/// dragging starts as soon as the handle is touched, and the rest of the
/// card scrolls the column as usual.
class HandleStatusBoard extends StatefulWidget {
  const HandleStatusBoard({super.key, this.orders = sampleOrders});

  final List<Order> orders;

  @override
  State<HandleStatusBoard> createState() => _HandleStatusBoardState();
}

class _HandleStatusBoardState extends State<HandleStatusBoard> {
  late final _orders = [...widget.orders];

  void _move(Order order, OrderStatus status) {
    final index = _orders.indexWhere((o) => o.id == order.id);
    setState(() {
      _orders[index] = Order(
        id: order.id,
        customer: order.customer,
        items: order.items,
        totalCents: order.totalCents,
        status: status,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Order board')),
      body: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(8),
        children: [
          for (final status in OrderStatus.values)
            SizedBox(
              width: 240,
              child: DragTarget<Order>(
                onWillAcceptWithDetails: (d) => d.data.status != status,
                onAcceptWithDetails: (d) => _move(d.data, status),
                builder: (context, candidates, rejected) {
                  final orders = [
                    for (final o in _orders)
                      if (o.status == status) o,
                  ];
                  return Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: candidates.isNotEmpty
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text('${status.label} (${orders.length})'),
                        ),
                        Expanded(
                          child: ListView(
                            key: ValueKey('column-${status.name}'),
                            children: [
                              for (final order in orders)
                                HandleOrderCard(order: order, onMove: _move),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class HandleOrderCard extends StatelessWidget {
  const HandleOrderCard({super.key, required this.order, this.onMove});

  final Order order;
  final void Function(Order order, OrderStatus status)? onMove;

  @override
  Widget build(BuildContext context) {
    final onMove = this.onMove;
    return Card(
      child: ListTile(
        // #docregion handle
        // Only the handle is draggable. Draggable, unlike
        // LongPressDraggable, starts at once; the list's vertical drag
        // still wins everywhere else on the card.
        leading: onMove == null
            ? const Icon(Icons.drag_indicator)
            : Draggable<Order>(
                data: order,
                feedback: Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 220,
                    child: HandleOrderCard(order: order),
                  ),
                ),
                child: MouseRegion(
                  key: ValueKey('handle-${order.id}'),
                  cursor: SystemMouseCursors.grab,
                  child: const Padding(
                    // A larger touch area than the 24-pixel icon.
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.drag_indicator),
                  ),
                ),
              ),
        // #enddocregion handle
        minLeadingWidth: 48,
        contentPadding: const EdgeInsets.only(right: 8),
        title: Text('#${order.id}'),
        subtitle: Text(order.customer, overflow: TextOverflow.ellipsis),
        // The menu from Chapter 12 stays: not everyone can drag.
        trailing: onMove == null
            ? null
            : PopupMenuButton<OrderStatus>(
                tooltip: 'Move order #${order.id}',
                onSelected: (status) => onMove(order, status),
                itemBuilder: (context) => [
                  for (final status in OrderStatus.values)
                    if (status != order.status)
                      PopupMenuItem(
                        value: status,
                        child: Text('Move to ${status.label}'),
                      ),
                ],
              ),
      ),
    );
  }
}

// Exercise 12.5 ---------------------------------------------------------

// #docregion controller
/// The strokes of a signature. A [ChangeNotifier], so the painter and the
/// buttons can listen to it without rebuilding the whole pad.
class SignatureController extends ChangeNotifier {
  final _strokes = <List<Offset>>[];

  /// Each stroke is the list of points of one finger movement.
  List<List<Offset>> get strokes => [
    for (final stroke in _strokes) List.unmodifiable(stroke),
  ];

  int get pointCount => _strokes.fold(0, (sum, s) => sum + s.length);

  void startStroke(Offset point) {
    _strokes.add([point]);
    notifyListeners();
  }

  void addPoint(Offset point) {
    _strokes.last.add(point);
    notifyListeners();
  }

  void clear() {
    _strokes.clear();
    notifyListeners();
  }
}
// #enddocregion controller

// #docregion painter
class SignaturePainter extends CustomPainter {
  // repaint: the painter repaints whenever the controller notifies, with
  // no widget rebuild at all.
  SignaturePainter(this.controller, {required this.color})
    : super(repaint: controller);

  final SignatureController controller;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = color;
    for (final stroke in controller.strokes) {
      if (stroke.length == 1) {
        // A tap: a dot, which a path of one point would not show.
        canvas.drawCircle(stroke.single, 1.5, dot);
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(SignaturePainter oldDelegate) =>
      oldDelegate.controller != controller || oldDelegate.color != color;
}
// #enddocregion painter

// #docregion pad
class SignaturePad extends StatefulWidget {
  const SignaturePad({super.key, required this.onDone});

  static const minPoints = 20;

  final ValueChanged<List<List<Offset>>> onDone;

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  final _controller = SignatureController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      spacing: 12,
      children: [
        AspectRatio(
          aspectRatio: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outline),
              borderRadius: BorderRadius.circular(12),
            ),
            // ClipRect: a finger that leaves the pad keeps sending points,
            // which must not be drawn over the rest of the page.
            child: ClipRect(
              child: GestureDetector(
                onPanStart: (d) => _controller.startStroke(d.localPosition),
                onPanUpdate: (d) => _controller.addPoint(d.localPosition),
                child: CustomPaint(
                  key: const ValueKey('signature'),
                  painter: SignaturePainter(
                    _controller,
                    color: scheme.onSurface,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                onPressed: _controller.pointCount == 0
                    ? null
                    : _controller.clear,
                child: const Text('Clear'),
              ),
              FilledButton(
                onPressed: _controller.pointCount < SignaturePad.minPoints
                    ? null
                    : () => widget.onDone(_controller.strokes),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
// #enddocregion pad
