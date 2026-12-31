import 'package:material_ui/material_ui.dart';

import '../ch09/orders.dart';

// #docregion favorite
/// A heart that pops when it is switched on.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.favorite,
    required this.onChanged,
  });

  final bool favorite;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
      onPressed: () => onChanged(!favorite),
      icon: AnimatedScale(
        scale: favorite ? 1.2 : 1.0,
        duration: Durations.short4,
        curve: Easing.emphasizedDecelerate,
        child: AnimatedSwitcher(
          duration: Durations.short4,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          // A different key tells AnimatedSwitcher that the child changed.
          child: Icon(
            favorite ? Icons.favorite : Icons.favorite_border,
            key: ValueKey(favorite),
            color: favorite ? Theme.of(context).colorScheme.error : null,
          ),
        ),
      ),
    );
  }
}
// #enddocregion favorite

// #docregion expandable
/// An order that shows its details when tapped.
class ExpandableOrderCard extends StatefulWidget {
  const ExpandableOrderCard({super.key, required this.order});

  final Order order;

  @override
  State<ExpandableOrderCard> createState() => _ExpandableOrderCardState();
}

class _ExpandableOrderCardState extends State<ExpandableOrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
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
              // Animates its own size whenever its child's size changes.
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
      ),
    );
  }
}
// #enddocregion expandable

// #docregion counter
/// A total that counts up or down to its new value.
class AnimatedTotal extends StatelessWidget {
  const AnimatedTotal({super.key, required this.cents});

  final int cents;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      // When cents changes, the animation runs from the current value to the
      // new one. There is no begin value: the first build shows cents.
      tween: IntTween(end: cents),
      duration: Durations.long2,
      curve: Easing.standard,
      builder: (context, value, child) =>
          Text(money(value), style: Theme.of(context).textTheme.headlineMedium),
    );
  }
}
// #enddocregion counter

/// The implicit animations on one page.
class ImplicitAnimationsDemo extends StatefulWidget {
  const ImplicitAnimationsDemo({super.key});

  @override
  State<ImplicitAnimationsDemo> createState() => _ImplicitAnimationsDemoState();
}

class _ImplicitAnimationsDemoState extends State<ImplicitAnimationsDemo> {
  bool _favorite = false;
  int _cents = 12900;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Implicit animations'),
        actions: [
          FavoriteButton(
            favorite: _favorite,
            onChanged: (value) => setState(() => _favorite = value),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AnimatedTotal(cents: _cents),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => setState(() => _cents += 4999),
                child: const Text('Add item'),
              ),
              OutlinedButton(
                onPressed: () => setState(() => _cents = 0),
                child: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final order in sampleOrders.take(3))
            ExpandableOrderCard(order: order),
        ],
      ),
    );
  }
}
