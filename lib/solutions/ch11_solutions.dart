import 'package:material_ui/material_ui.dart';

import '../ch09/orders.dart';
import '../ch11/status_colors.dart';
import '../ch11/window_size.dart';

// Exercise 11.1 ---------------------------------------------------------

// #docregion variants
/// A strong orange, to make the differences between variants easy to see.
const orangeSeed = Color(0xFFE65100);

ColorScheme schemeFor(
  DynamicSchemeVariant variant, {
  Brightness brightness = Brightness.light,
}) => ColorScheme.fromSeed(
  seedColor: orangeSeed,
  dynamicSchemeVariant: variant,
  brightness: brightness,
);
// #enddocregion variants

// Exercise 11.3 ---------------------------------------------------------

// #docregion canceled
/// `OrderStatus` with a fourth value. In your app, add `canceled` to
/// `OrderStatus` itself; it is a separate enum here only so that the
/// book's other examples stay as they are.
enum TrackedStatus {
  open('Open'),
  shipped('Shipped'),
  delivered('Delivered'),
  canceled('Canceled');

  const TrackedStatus(this.label);
  final String label;
}

@immutable
class TrackedStatusColors extends ThemeExtension<TrackedStatusColors> {
  const TrackedStatusColors({
    required this.open,
    required this.shipped,
    required this.delivered,
    required this.canceled,
  });

  factory TrackedStatusColors.forBrightness(Brightness brightness) =>
      TrackedStatusColors(
        open: StatusStyle.fromSeed(const Color(0xFFF2A900), brightness),
        shipped: StatusStyle.fromSeed(const Color(0xFF1E88E5), brightness),
        delivered: StatusStyle.fromSeed(const Color(0xFF2E7D32), brightness),
        // A gray-blue seed: canceled orders need no attention.
        canceled: StatusStyle.fromSeed(const Color(0xFF78909C), brightness),
      );

  final StatusStyle open;
  final StatusStyle shipped;
  final StatusStyle delivered;
  final StatusStyle canceled;

  // Without the last case, this switch no longer compiles: the compiler
  // finds every place that must learn about the new status.
  StatusStyle forStatus(TrackedStatus status) => switch (status) {
    TrackedStatus.open => open,
    TrackedStatus.shipped => shipped,
    TrackedStatus.delivered => delivered,
    TrackedStatus.canceled => canceled,
  };

  @override
  TrackedStatusColors copyWith({
    StatusStyle? open,
    StatusStyle? shipped,
    StatusStyle? delivered,
    StatusStyle? canceled,
  }) => TrackedStatusColors(
    open: open ?? this.open,
    shipped: shipped ?? this.shipped,
    delivered: delivered ?? this.delivered,
    canceled: canceled ?? this.canceled,
  );

  @override
  TrackedStatusColors lerp(TrackedStatusColors? other, double t) {
    if (other == null) return this;
    return TrackedStatusColors(
      open: StatusStyle.lerp(open, other.open, t),
      shipped: StatusStyle.lerp(shipped, other.shipped, t),
      delivered: StatusStyle.lerp(delivered, other.delivered, t),
      canceled: StatusStyle.lerp(canceled, other.canceled, t),
    );
  }
}
// #enddocregion canceled

// Exercise 11.5 ---------------------------------------------------------

// #docregion dashboard
/// One column of cards on compact windows, three side by side from medium
/// up, and a revenue summary above the grid from large up.
class AdaptiveDashboard extends StatelessWidget {
  const AdaptiveDashboard({super.key, required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final sizeClass = WindowSizeClass.of(context);
    final cards = [
      for (final status in OrderStatus.values)
        StatusCard(
          status: status,
          count: orders.where((o) => o.status == status).length,
        ),
    ];
    if (sizeClass == WindowSizeClass.compact) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final card in cards)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: card),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (sizeClass >= WindowSizeClass.large) ...[
          RevenueSummary(orders: orders),
          const SizedBox(height: 16),
        ],
        // Cards in a row take the height of their content, so larger
        // text makes them taller instead of overflowing a fixed cell.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [for (final card in cards) Expanded(child: card)],
        ),
      ],
    );
  }
}
// #enddocregion dashboard

class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.status, required this.count});

  final OrderStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: ValueKey('card-${status.name}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            StatusChip(status: status),
            Text(
              '$count orders',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class RevenueSummary extends StatelessWidget {
  const RevenueSummary({super.key, required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final total = orders.fold(0, (sum, o) => sum + o.totalCents);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(child: Text('Total revenue', style: textTheme.titleLarge)),
            Text(money(total), style: textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}
