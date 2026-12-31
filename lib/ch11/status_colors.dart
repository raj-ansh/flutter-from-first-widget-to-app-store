import 'package:material_ui/material_ui.dart';

import '../ch09/orders.dart';

// #docregion style
/// A background color and a text color that are readable on it.
@immutable
class StatusStyle {
  const StatusStyle({required this.background, required this.foreground});

  /// Takes the container colors of a scheme generated from [seed], so the
  /// pair has enough contrast in both light and dark themes.
  factory StatusStyle.fromSeed(Color seed, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return StatusStyle(
      background: scheme.primaryContainer,
      foreground: scheme.onPrimaryContainer,
    );
  }

  final Color background;
  final Color foreground;

  static StatusStyle lerp(StatusStyle a, StatusStyle b, double t) =>
      StatusStyle(
        background: Color.lerp(a.background, b.background, t)!,
        foreground: Color.lerp(a.foreground, b.foreground, t)!,
      );
}
// #enddocregion style

// #docregion extension
/// App-specific colors that Material's [ColorScheme] has no role for.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.open,
    required this.shipped,
    required this.delivered,
  });

  factory StatusColors.forBrightness(Brightness brightness) => StatusColors(
    open: StatusStyle.fromSeed(const Color(0xFFF2A900), brightness),
    shipped: StatusStyle.fromSeed(const Color(0xFF1E88E5), brightness),
    delivered: StatusStyle.fromSeed(const Color(0xFF2E7D32), brightness),
  );

  final StatusStyle open;
  final StatusStyle shipped;
  final StatusStyle delivered;

  StatusStyle forStatus(OrderStatus status) => switch (status) {
    OrderStatus.open => open,
    OrderStatus.shipped => shipped,
    OrderStatus.delivered => delivered,
  };

  /// The extension of the nearest theme. Every theme of the app must
  /// register one: see `AppTheme`.
  static StatusColors of(BuildContext context) =>
      Theme.of(context).extension<StatusColors>()!;

  @override
  StatusColors copyWith({
    StatusStyle? open,
    StatusStyle? shipped,
    StatusStyle? delivered,
  }) => StatusColors(
    open: open ?? this.open,
    shipped: shipped ?? this.shipped,
    delivered: delivered ?? this.delivered,
  );

  /// Called while the app animates from one theme to another.
  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      open: StatusStyle.lerp(open, other.open, t),
      shipped: StatusStyle.lerp(shipped, other.shipped, t),
      delivered: StatusStyle.lerp(delivered, other.delivered, t),
    );
  }
}
// #enddocregion extension

// #docregion chip
/// A small label that shows an order's status in the status colors.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final style = StatusColors.of(context).forStatus(status);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: style.background,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          status.label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: style.foreground),
        ),
      ),
    );
  }
}
// #enddocregion chip
