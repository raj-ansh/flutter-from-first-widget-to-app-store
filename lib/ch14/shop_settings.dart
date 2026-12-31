import 'package:material_ui/material_ui.dart';

// #docregion model
/// The parts of [ShopSettings] a widget can depend on.
enum SettingsAspect { currency, density }

/// Shop-wide settings. A widget that depends on one aspect rebuilds only
/// when that aspect changes.
class ShopSettings extends InheritedModel<SettingsAspect> {
  const ShopSettings({
    super.key,
    required this.currency,
    required this.compact,
    required super.child,
  });

  final String currency;
  final bool compact;

  static String currencyOf(BuildContext context) =>
      _of(context, SettingsAspect.currency).currency;

  static bool compactOf(BuildContext context) =>
      _of(context, SettingsAspect.density).compact;

  static ShopSettings _of(BuildContext context, SettingsAspect aspect) {
    final settings = InheritedModel.inheritFrom<ShopSettings>(
      context,
      aspect: aspect,
    );
    assert(settings != null, 'No ShopSettings found above $context.');
    return settings!;
  }

  /// Has anything changed at all?
  @override
  bool updateShouldNotify(ShopSettings oldWidget) =>
      currency != oldWidget.currency || compact != oldWidget.compact;

  /// Has anything changed that *this* dependent uses?
  @override
  bool updateShouldNotifyDependent(
    ShopSettings oldWidget,
    Set<SettingsAspect> dependencies,
  ) =>
      (dependencies.contains(SettingsAspect.currency) &&
          currency != oldWidget.currency) ||
      (dependencies.contains(SettingsAspect.density) &&
          compact != oldWidget.compact);
}
// #enddocregion model

class ShopSettingsDemo extends StatefulWidget {
  const ShopSettingsDemo({super.key});

  @override
  State<ShopSettingsDemo> createState() => _ShopSettingsDemoState();
}

class _ShopSettingsDemoState extends State<ShopSettingsDemo> {
  String _currency = 'USD';
  bool _compact = false;

  @override
  Widget build(BuildContext context) {
    return ShopSettings(
      currency: _currency,
      compact: _compact,
      child: Scaffold(
        appBar: AppBar(title: const Text('InheritedModel')),
        body: ListView(
          children: [
            SwitchListTile(
              title: const Text('Compact lists'),
              value: _compact,
              onChanged: (value) => setState(() => _compact = value),
            ),
            ListTile(
              title: const Text('Currency'),
              trailing: DropdownButton<String>(
                value: _currency,
                items: const [
                  DropdownMenuItem(value: 'USD', child: Text('USD')),
                  DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                ],
                onChanged: (value) => setState(() => _currency = value!),
              ),
            ),
            Builder(
              builder: (context) => ListTile(
                dense: ShopSettings.compactOf(context),
                title: const Text('Depends on density only'),
              ),
            ),
            Builder(
              builder: (context) => ListTile(
                title: Text('Prices in ${ShopSettings.currencyOf(context)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
