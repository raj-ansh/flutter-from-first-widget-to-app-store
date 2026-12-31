import 'dart:math';

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

// #docregion spring
/// A child that can be dragged anywhere and springs back when released.
class SpringCard extends StatefulWidget {
  const SpringCard({super.key, required this.child});

  final Widget child;

  static final spring = SpringDescription.withDurationAndBounce(
    duration: Durations.long2,
    bounce: 0.4,
  );

  @override
  State<SpringCard> createState() => _SpringCardState();
}

class _SpringCardState extends State<SpringCard>
    with SingleTickerProviderStateMixin {
  // Unbounded: a spring overshoots, so values outside 0..1 are expected.
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
  )..addListener(_follow);
  Offset _offset = Offset.zero;
  Offset _released = Offset.zero;

  /// Moves the child along the way home as the spring advances.
  void _follow() => setState(() {
    _offset = Offset.lerp(_released, Offset.zero, _controller.value)!;
  });

  void _onPanEnd(DragEndDetails details) {
    _released = _offset;
    // The progress p goes from 0 (released) to 1 (home), so the offset is
    // _released * (1 - p). Project the fling velocity onto that path.
    final squared = _released.distanceSquared;
    final v = details.velocity.pixelsPerSecond;
    final progressVelocity = squared == 0
        ? 0.0
        : -(v.dx * _released.dx + v.dy * _released.dy) / squared;
    _controller.animateWith(
      SpringSimulation(SpringCard.spring, 0, 1, progressVelocity),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (_) => _controller.stop(),
      onPanUpdate: (details) => setState(() => _offset += details.delta),
      onPanEnd: _onPanEnd,
      child: Transform.translate(offset: _offset, child: widget.child),
    );
  }
}
// #enddocregion spring

// #docregion ring-painter
/// Paints a ring that is filled to [progress], an animation from 0 to 1.
class RingPainter extends CustomPainter {
  // repaint: the painter repaints on every tick, without a rebuild.
  RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.1;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * pi, false, paint..color = trackColor);
    canvas.drawArc(
      rect,
      -pi / 2, // start at the top
      2 * pi * progress.value.clamp(0.0, 1.0),
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}
// #enddocregion ring-painter

// #docregion ring
/// A progress ring that animates from its old value to the new one.
class ProgressRing extends StatefulWidget {
  const ProgressRing({super.key, required this.progress, this.size = 120});

  final double progress;
  final double size;

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Durations.long2,
  );
  late Animation<double> _value = AlwaysStoppedAnimation(widget.progress);

  @override
  void didUpdateWidget(ProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.progress == oldWidget.progress) return;
    // Start from the value shown now, even in the middle of an animation.
    _value = _controller.drive(
      Tween(
        begin: _value.value,
        end: widget.progress,
      ).chain(CurveTween(curve: Easing.standard)),
    );
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(
        painter: RingPainter(
          progress: _value,
          color: scheme.primary,
          trackColor: scheme.surfaceContainerHighest,
        ),
        child: Center(
          // Rebuilds only the text on each tick.
          child: AnimatedBuilder(
            animation: _value,
            builder: (context, _) => Text(
              '${(_value.value * 100).round()}%',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ),
    );
  }
}
// #enddocregion ring

/// The spring card and the progress ring on one page.
class MotionDemo extends StatefulWidget {
  const MotionDemo({super.key});

  @override
  State<MotionDemo> createState() => _MotionDemoState();
}

class _MotionDemoState extends State<MotionDemo> {
  double _progress = 0.25;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Physics and painting')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: SpringCard(
                child: Card(
                  child: SizedBox(
                    width: 200,
                    height: 120,
                    child: Center(
                      child: Text(
                        'Drag me and let go',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ProgressRing(progress: _progress),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              children: [
                for (final value in [0.0, 0.25, 0.5, 1.0])
                  OutlinedButton(
                    onPressed: () => setState(() => _progress = value),
                    child: Text('${(value * 100).round()}%'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
