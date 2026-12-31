import 'dart:async';

import 'package:material_ui/material_ui.dart';

// #docregion badge
class InfoBadge extends StatelessWidget {
  const InfoBadge({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: scheme.onSecondaryContainer),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: scheme.onSecondaryContainer)),
        ],
      ),
    );
  }
}

class InfoBadges extends StatelessWidget {
  const InfoBadges({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 8,
    children: [
      InfoBadge(icon: Icons.local_shipping, label: 'Free delivery'),
      InfoBadge(icon: Icons.eco, label: 'Organic'),
      InfoBadge(icon: Icons.star, label: 'Bestseller'),
    ],
  );
}
// #enddocregion badge

// #docregion countdown
class CountdownTimer extends StatefulWidget {
  const CountdownTimer({
    super.key,
    required this.seconds,
    required this.onFinished,
  });

  final int seconds;
  final VoidCallback onFinished;

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  late int _left;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  /// A new duration from the parent starts the countdown again. Without
  /// this, the widget would keep counting down the old number.
  @override
  void didUpdateWidget(CountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.seconds != oldWidget.seconds) _start();
  }

  void _start() {
    _timer?.cancel();
    _left = widget.seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _left--);
      if (_left == 0) {
        timer.cancel();
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // a running timer would call setState after dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Text('$_left s', style: Theme.of(context).textTheme.displaySmall);
}
// #enddocregion countdown

// #docregion config
/// Chapter 6's AppConfig with a locale.
class LocaleAppConfig extends InheritedWidget {
  const LocaleAppConfig({
    super.key,
    required this.currencySymbol,
    required this.showPricesWithTax,
    required this.locale,
    required super.child,
  });

  final String currencySymbol;
  final bool showPricesWithTax;
  final String locale; // 'en_US' or 'de_DE'

  static LocaleAppConfig of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LocaleAppConfig>()!;

  @override
  bool updateShouldNotify(LocaleAppConfig oldWidget) =>
      currencySymbol != oldWidget.currencySymbol ||
      showPricesWithTax != oldWidget.showPricesWithTax ||
      locale != oldWidget.locale; // forgetting this one hides changes
}

/// $3.00 in the US, 3,00 € in Germany. Chapter 19's NumberFormat knows
/// every locale's rules; this handles only the two in the exercise.
String formatPrice(double amount, String symbol, String locale) {
  final digits = amount.toStringAsFixed(2);
  return switch (locale) {
    'de_DE' => '${digits.replaceAll('.', ',')} $symbol',
    _ => '$symbol$digits',
  };
}

class LocalePriceLabel extends StatelessWidget {
  const LocalePriceLabel(this.netPrice, {super.key});

  final double netPrice;

  @override
  Widget build(BuildContext context) {
    final config = LocaleAppConfig.of(context);
    final price = config.showPricesWithTax ? netPrice * 1.2 : netPrice;
    return Text(formatPrice(price, config.currencySymbol, config.locale));
  }
}
// #enddocregion config
