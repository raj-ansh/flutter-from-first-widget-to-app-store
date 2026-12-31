import 'package:material_ui/material_ui.dart';

// #docregion sync
/// An icon that spins while [syncing] is true.
class SyncIndicator extends StatefulWidget {
  const SyncIndicator({super.key, required this.syncing});

  final bool syncing;

  @override
  State<SyncIndicator> createState() => _SyncIndicatorState();
}

class _SyncIndicatorState extends State<SyncIndicator>
    with SingleTickerProviderStateMixin {
  // vsync: this connects the controller to the screen's frame callbacks.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void initState() {
    super.initState();
    if (widget.syncing) _controller.repeat();
  }

  @override
  void didUpdateWidget(SyncIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.syncing == oldWidget.syncing) return;
    if (widget.syncing) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose(); // stops the ticker
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: const Icon(Icons.sync),
    );
  }
}
// #enddocregion sync

// #docregion badge
/// A cart icon with a count that bounces whenever the count goes up.
class CartBadge extends StatefulWidget {
  const CartBadge({super.key, required this.count});

  final int count;

  @override
  State<CartBadge> createState() => _CartBadgeState();
}

class _CartBadgeState extends State<CartBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Durations.medium2,
  );

  // Grows quickly, then settles back with a small overshoot.
  late final Animation<double> _scale = _controller.drive(
    TweenSequence([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.4,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.4,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 60,
      ),
    ]),
  );

  @override
  void didUpdateWidget(CartBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count > oldWidget.count) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Badge.count(
        count: widget.count,
        isLabelVisible: widget.count > 0,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
// #enddocregion badge

/// The explicit animations on one page.
class ExplicitAnimationsDemo extends StatefulWidget {
  const ExplicitAnimationsDemo({super.key});

  @override
  State<ExplicitAnimationsDemo> createState() => _ExplicitAnimationsDemoState();
}

class _ExplicitAnimationsDemoState extends State<ExplicitAnimationsDemo> {
  bool _syncing = false;
  int _cart = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explicit animations'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: CartBadge(count: _cart),
          ),
        ],
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Sync orders'),
            secondary: SyncIndicator(syncing: _syncing),
            value: _syncing,
            onChanged: (value) => setState(() => _syncing = value),
          ),
          ListTile(
            title: const Text('Add to cart'),
            trailing: const Icon(Icons.add_shopping_cart),
            onTap: () => setState(() => _cart++),
          ),
        ],
      ),
    );
  }
}
