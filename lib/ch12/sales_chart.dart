import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../ch09/orders.dart';

/// Revenue on one day.
class DailySales {
  const DailySales(this.day, this.cents);

  final String day;
  final int cents;
}

const weekSales = [
  DailySales('Mon', 84250),
  DailySales('Tue', 61200),
  DailySales('Wed', 123400),
  DailySales('Thu', 97500),
  DailySales('Fri', 142800),
  DailySales('Sat', 168300),
  DailySales('Sun', 75600),
];

// #docregion painter
/// Paints one bar per day, with the day's name below it.
class SalesChartPainter extends CustomPainter {
  SalesChartPainter({
    required this.sales,
    required this.barColor,
    required this.selectedColor,
    required this.labelStyle,
    required this.textDirection,
    this.selected,
  });

  final List<DailySales> sales;
  final Color barColor;
  final Color selectedColor;
  final TextStyle labelStyle;
  final TextDirection textDirection;
  final int? selected;

  static const labelHeight = 24.0;
  static const gapFraction = 0.3; // of each bar's slot

  @override
  void paint(Canvas canvas, Size size) {
    if (sales.isEmpty) return;
    final chartHeight = size.height - labelHeight;
    final maxCents = sales.map((s) => s.cents).reduce(max);
    final slot = size.width / sales.length;
    final paint = Paint();

    for (var i = 0; i < sales.length; i++) {
      final barHeight = maxCents == 0
          ? 0.0
          : chartHeight * sales[i].cents / maxCents;
      final bar = Rect.fromLTWH(
        i * slot + slot * gapFraction / 2,
        chartHeight - barHeight,
        slot * (1 - gapFraction),
        barHeight,
      );
      paint.color = i == selected ? selectedColor : barColor;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          bar,
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        paint,
      );

      final label = TextPainter(
        text: TextSpan(text: sales[i].day, style: labelStyle),
        textAlign: TextAlign.center,
        textDirection: textDirection,
      )..layout(minWidth: slot, maxWidth: slot);
      label.paint(canvas, Offset(i * slot, chartHeight + 4));
      label.dispose();
    }

    canvas.drawLine(
      Offset(0, chartHeight),
      Offset(size.width, chartHeight),
      Paint()
        ..color = barColor
        ..strokeWidth = 1,
    );
  }

  /// Repaint only when something that affects the picture has changed.
  @override
  bool shouldRepaint(SalesChartPainter oldDelegate) =>
      oldDelegate.sales != sales ||
      oldDelegate.selected != selected ||
      oldDelegate.barColor != barColor ||
      oldDelegate.selectedColor != selectedColor ||
      oldDelegate.labelStyle != labelStyle ||
      oldDelegate.textDirection != textDirection;

  /// The index of the bar slot at [position], or null outside the bars.
  static int? barAt(Offset position, Size size, int count) {
    if (count == 0 || position.dy < 0 || position.dy > size.height) {
      return null;
    }
    final index = (position.dx / (size.width / count)).floor();
    return index >= 0 && index < count ? index : null;
  }
}
// #enddocregion painter

// #docregion sparkline
/// A line through the values, scaled to fill the available size.
class SparklinePainter extends CustomPainter {
  SparklinePainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final low = values.reduce(min);
    final range = max(values.reduce(max) - low, 1e-9);
    final step = size.width / (values.length - 1);

    Offset point(int i) =>
        Offset(i * step, size.height * (1 - (values[i] - low) / range));

    final path = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(point(i).dx, point(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(point(values.length - 1), 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(SparklinePainter oldDelegate) =>
      // The list is created anew on every build, so compare contents.
      !listEquals(oldDelegate.values, values) || oldDelegate.color != color;
}
// #enddocregion sparkline

// #docregion chart
/// A bar chart that shows the value of the bar the user taps.
class SalesChart extends StatefulWidget {
  const SalesChart({super.key, required this.sales, this.height = 220});

  final List<DailySales> sales;
  final double height;

  @override
  State<SalesChart> createState() => _SalesChartState();
}

class _SalesChartState extends State<SalesChart> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sales = widget.sales;
    final selected = _selected;
    final summary = [for (final s in sales) '${s.day} ${money(s.cents)}']
        .join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          selected == null
              ? 'Tap a bar for details'
              : '${sales[selected].day}: ${money(sales[selected].cents)}',
          key: const Key('chart-caption'),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: widget.height,
          // A canvas has no text a screen reader can read: describe it.
          child: Semantics(
            container: true,
            label: 'Sales per day: $summary',
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                return GestureDetector(
                  onTapUp: (details) => setState(
                    () => _selected = SalesChartPainter.barAt(
                      details.localPosition,
                      size,
                      sales.length,
                    ),
                  ),
                  child: CustomPaint(
                    size: size,
                    painter: SalesChartPainter(
                      sales: sales,
                      barColor: theme.colorScheme.primaryContainer,
                      selectedColor: theme.colorScheme.primary,
                      labelStyle: theme.textTheme.labelMedium!,
                      textDirection: Directionality.of(context),
                      selected: selected,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
// #enddocregion chart

/// The chart and a sparkline of the same data, on a page.
class SalesChartPage extends StatelessWidget {
  const SalesChartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly sales')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: SalesChart(sales: weekSales),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Trend'),
              trailing: SizedBox(
                width: 120,
                height: 32,
                child: CustomPaint(
                  painter: SparklinePainter(
                    values: [for (final s in weekSales) s.cents.toDouble()],
                    color: scheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
