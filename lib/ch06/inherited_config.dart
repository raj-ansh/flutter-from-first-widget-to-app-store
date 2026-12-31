import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: InheritedConfigDemo()));

// #docregion inherited
/// Makes app-wide configuration available to every descendant.
class AppConfig extends InheritedWidget {
  const AppConfig({
    super.key,
    required this.currencySymbol,
    required this.showPricesWithTax,
    required super.child,
  });

  final String currencySymbol;
  final bool showPricesWithTax;

  /// Finds the nearest AppConfig and registers [context] as a dependent,
  /// so the caller rebuilds when the configuration changes.
  static AppConfig of(BuildContext context) {
    final config = context.dependOnInheritedWidgetOfExactType<AppConfig>();
    assert(config != null, 'No AppConfig found above this widget');
    return config!;
  }

  /// Like [of], but returns null instead of failing when there is none.
  static AppConfig? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppConfig>();

  @override
  bool updateShouldNotify(AppConfig oldWidget) =>
      currencySymbol != oldWidget.currencySymbol ||
      showPricesWithTax != oldWidget.showPricesWithTax;
}
// #enddocregion inherited

// #docregion consumer
/// Displays a price using the configuration found in the widget tree.
class PriceLabel extends StatelessWidget {
  const PriceLabel(this.netPrice, {super.key});

  final double netPrice;

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.of(context);
    final price = config.showPricesWithTax ? netPrice * 1.2 : netPrice;
    final suffix = config.showPricesWithTax ? ' incl. tax' : ' excl. tax';
    return Text('${config.currencySymbol}${price.toStringAsFixed(2)}$suffix');
  }
}
// #enddocregion consumer

// #docregion demo
class InheritedConfigDemo extends StatefulWidget {
  const InheritedConfigDemo({super.key});

  @override
  State<InheritedConfigDemo> createState() => _InheritedConfigDemoState();
}

class _InheritedConfigDemoState extends State<InheritedConfigDemo> {
  bool _withTax = false;

  @override
  Widget build(BuildContext context) {
    return AppConfig(
      currencySymbol: '€',
      showPricesWithTax: _withTax,
      child: Scaffold(
        appBar: AppBar(title: const Text('InheritedWidget')),
        body: Column(
          children: [
            SwitchListTile(
              title: const Text('Show prices with tax'),
              value: _withTax,
              onChanged: (v) => setState(() => _withTax = v),
            ),
            // These widgets are const: they are not rebuilt by the parent,
            // yet they update because they depend on AppConfig.
            const ListTile(title: Text('Coffee'), trailing: PriceLabel(3)),
            const ListTile(title: Text('Bagel'), trailing: PriceLabel(2.5)),
          ],
        ),
      ),
    );
  }
}

// #enddocregion demo
