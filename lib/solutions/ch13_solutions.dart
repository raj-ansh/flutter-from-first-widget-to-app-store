import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../ch09/orders.dart';
import '../ch12/sales_chart.dart' show DailySales, weekSales;

// Exercise 13.1 ---------------------------------------------------------

// #docregion colored-card
/// Chapter 13's expandable card, with a background that changes color.
class ColoredExpandableOrderCard extends StatefulWidget {
  const ColoredExpandableOrderCard({super.key, required this.order});

  final Order order;

  @override
  State<ColoredExpandableOrderCard> createState() =>
      _ColoredExpandableOrderCardState();
}

class _ColoredExpandableOrderCardState
    extends State<ColoredExpandableOrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: AnimatedContainer(
        duration: Durations.medium2,
        curve: Easing.standard,
        color: _expanded
            ? scheme.secondaryContainer
            : scheme.surfaceContainerLow,
        // InkWell draws its ripple on the nearest Material. Without this
        // transparent Material, that is the Card, which the container's
        // color now covers: the ripple would be invisible.
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            // The text color follows the background, for contrast.
            child: AnimatedDefaultTextStyle(
              duration: Durations.medium2,
              style: DefaultTextStyle.of(context).style.copyWith(
                color: _expanded
                    ? scheme.onSecondaryContainer
                    : scheme.onSurface,
              ),
              // The child: the Padding and Column of Chapter 13, unchanged.
              // #enddocregion colored-card
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('Order #${order.id}')),
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0,
                          duration: Durations.medium2,
                          child: const Icon(Icons.expand_more),
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: Durations.medium2,
                      curve: Easing.standard,
                      alignment: Alignment.topCenter,
                      child: _expanded
                          ? Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                '${order.customer} · ${order.items} items · '
                                '${money(order.totalCents)}',
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
              // #docregion colored-card
            ),
          ),
        ),
      ),
    );
  }
}
// #enddocregion colored-card

// Exercise 13.3 ---------------------------------------------------------

// #docregion shaker
/// Shakes its child horizontally three times when [ShakerState.shake] is
/// called. Give it a `GlobalKey<ShakerState>` to call it.
class Shaker extends StatefulWidget {
  const Shaker({super.key, required this.child, this.distance = 10});

  final Widget child;

  /// How far the child moves to each side, in logical pixels.
  final double distance;

  @override
  State<Shaker> createState() => ShakerState();
}

class ShakerState extends State<Shaker> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  // Right, left, right, left, right, left and back to the middle. Each
  // step's weight is the distance it covers, so the speed stays even.
  late final Animation<double> _offset = TweenSequence<double>([
    for (final (from, to) in const [
      (0.0, 1.0),
      (1.0, -1.0),
      (-1.0, 1.0),
      (1.0, -1.0),
      (-1.0, 1.0),
      (1.0, -1.0),
      (-1.0, 0.0),
    ])
      TweenSequenceItem(
        tween: Tween(begin: from, end: to),
        weight: (to - from).abs(),
      ),
  ]).animate(_controller);

  void shake() {
    // With reduced motion, the error messages alone must do.
    if (MediaQuery.disableAnimationsOf(context)) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offset,
      // Transform moves the painting only; the layout does not change.
      builder: (context, child) => Transform.translate(
        offset: Offset(_offset.value * widget.distance, 0),
        child: child,
      ),
      child: widget.child,
    );
  }
}
// #enddocregion shaker

/// A small form with the same button as Chapter 8's registration page, to
/// test the shake on its own.
class ShakeDemoForm extends StatefulWidget {
  const ShakeDemoForm({super.key});

  @override
  State<ShakeDemoForm> createState() => _ShakeDemoFormState();
}

class _ShakeDemoFormState extends State<ShakeDemoForm> {
  final _formKey = GlobalKey<FormState>();
  final _shaker = GlobalKey<ShakerState>();

  // #docregion use-shaker
  void _submit() {
    if (!_formKey.currentState!.validate()) {
      _shaker.currentState!.shake();
      return;
    }
    // ... register as before
  }
  // #enddocregion use-shaker

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (v) => v!.trim().isEmpty ? 'Enter your name' : null,
          ),
          const SizedBox(height: 16),
          Shaker(
            key: _shaker,
            child: FilledButton(
              onPressed: _submit,
              child: const Text('Create account'),
            ),
          ),
        ],
      ),
    );
  }
}

// Exercise 13.5 ---------------------------------------------------------

const lastWeekSales = [
  DailySales('Mon', 72100),
  DailySales('Tue', 88400),
  DailySales('Wed', 95300),
  DailySales('Thu', 70200),
  DailySales('Fri', 131900),
  DailySales('Sat', 154000),
  DailySales('Sun', 98800),
];

// #docregion bars-painter
/// Paints bars whose heights move from [from] to [to] as [animation] runs
/// from 0 to 1. Heights are fractions of the chart's height.
class AnimatedBarsPainter extends CustomPainter {
  // repaint: the painter repaints on every tick of the animation, with
  // no widget rebuild.
  AnimatedBarsPainter({
    required this.animation,
    required this.from,
    required this.to,
    required this.days,
    required this.staggered,
    required this.barColor,
    required this.labelStyle,
    required this.textDirection,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<double> from;
  final List<double> to;
  final List<String> days;
  final bool staggered;
  final Color barColor;
  final TextStyle labelStyle;
  final TextDirection textDirection;

  static const labelHeight = 24.0;

  /// The height of every bar at animation value [t].
  static List<double> fractionsAt(
    double t,
    List<double> from,
    List<double> to, {
    required bool staggered,
  }) {
    final n = to.length;
    return [
      for (var i = 0; i < n; i++)
        _lerp(from[i], to[i], _progress(t, i, n, staggered)),
    ];
  }

  static double _progress(double t, int i, int n, bool staggered) {
    if (!staggered || n == 1) return Curves.easeInOutCubic.transform(t);
    // Each bar grows during half of the animation. The starts are spread
    // over the first half, so the last bar starts as the first ends.
    final start = 0.5 * i / (n - 1);
    return Interval(
      start,
      start + 0.5,
      curve: Curves.easeOutCubic,
    ).transform(t);
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  List<double> get fractions =>
      fractionsAt(animation.value, from, to, staggered: staggered);

  @override
  void paint(Canvas canvas, Size size) {
    final chartHeight = size.height - labelHeight;
    final slot = size.width / days.length;
    final paint = Paint()..color = barColor;
    final heights = fractions;
    for (var i = 0; i < days.length; i++) {
      final barHeight = chartHeight * heights[i];
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            i * slot + slot * 0.15,
            chartHeight - barHeight,
            slot * 0.7,
            barHeight,
          ),
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        paint,
      );
      final label = TextPainter(
        text: TextSpan(text: days[i], style: labelStyle),
        textAlign: TextAlign.center,
        textDirection: textDirection,
      )..layout(minWidth: slot, maxWidth: slot);
      label.paint(canvas, Offset(i * slot, chartHeight + 4));
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(AnimatedBarsPainter oldDelegate) =>
      oldDelegate.animation != animation ||
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.staggered != staggered ||
      oldDelegate.barColor != barColor ||
      oldDelegate.labelStyle != labelStyle ||
      oldDelegate.textDirection != textDirection;
}
// #enddocregion bars-painter

// #docregion animated-chart
class AnimatedSalesChart extends StatefulWidget {
  const AnimatedSalesChart({
    super.key,
    this.weeks = const {'Last week': lastWeekSales, 'This week': weekSales},
    this.height = 220,
  });

  /// The data of every week, by name. The last week is shown first.
  final Map<String, List<DailySales>> weeks;
  final double height;

  @override
  State<AnimatedSalesChart> createState() => _AnimatedSalesChartState();
}

class _AnimatedSalesChartState extends State<AnimatedSalesChart>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Durations.extralong4, // 1 second
  );
  late String _week = widget.weeks.keys.last;
  late List<double> _to = _fractionsOf(_week);
  late List<double> _from = List.filled(_to.length, 0.0);
  bool _staggered = true;
  bool _started = false;

  /// One scale for all weeks, so equal sales have equal heights.
  late final int _maxCents = widget.weeks.values
      .expand((week) => week)
      .map((s) => s.cents)
      .reduce(max);

  List<double> _fractionsOf(String week) => [
    for (final s in widget.weeks[week]!) s.cents / _maxCents,
  ];

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true; // MediaQuery cannot be read in initState
    if (_reduceMotion) {
      _controller.value = 1; // show the final picture at once
    } else {
      _controller.forward();
    }
  }

  void _select(String week) {
    setState(() {
      // Start from the heights on screen now, even in mid-animation.
      _from = AnimatedBarsPainter.fractionsAt(
        _controller.value,
        _from,
        _to,
        staggered: _staggered,
      );
      _to = _fractionsOf(week);
      _staggered = false;
      _week = week;
    });
    if (_reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sales = widget.weeks[_week]!;
    final summary = [for (final s in sales) '${s.day} ${money(s.cents)}']
        .join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        SegmentedButton<String>(
          segments: [
            for (final week in widget.weeks.keys)
              ButtonSegment(value: week, label: Text(week)),
          ],
          selected: {_week},
          onSelectionChanged: (selection) => _select(selection.single),
        ),
        SizedBox(
          height: widget.height,
          width: double.infinity,
          child: Semantics(
            container: true,
            label: '$_week, sales per day: $summary',
            child: CustomPaint(
              key: const ValueKey('bars'),
              painter: AnimatedBarsPainter(
                animation: _controller,
                from: _from,
                to: _to,
                days: [for (final s in sales) s.day],
                staggered: _staggered,
                barColor: theme.colorScheme.primary,
                labelStyle: theme.textTheme.labelMedium!,
                textDirection: Directionality.of(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
// #enddocregion animated-chart
