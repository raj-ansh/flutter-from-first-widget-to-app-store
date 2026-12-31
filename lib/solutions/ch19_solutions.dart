import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ch11/app_theme.dart';
import '../ch14/cart_model.dart';
import '../ch17/settings_store.dart';
import '../ch19/cart_summary_page.dart';
import '../l10n/app_localizations.dart';
import 'l10n/solutions_localizations.dart';

// Exercise 19.1 ---------------------------------------------------------

// #docregion remove-all
/// An app bar action that empties the cart after asking.
class RemoveAllButton extends StatelessWidget {
  const RemoveAllButton({super.key, required this.cart});

  final CartModel cart;

  Future<void> _confirm(BuildContext context) async {
    final s = SolutionsLocalizations.of(context);
    final count = cart.count;
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.removeAllTitle),
        content: Text(s.removeAllMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            // Flutter translates common labels in 90+ languages.
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.remove),
          ),
        ],
      ),
    );
    if (remove != true || !context.mounted) return;
    cart.clear();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.itemsRemoved(count))));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: cart,
    builder: (context, _) => TextButton(
      onPressed: cart.isEmpty ? null : () => _confirm(context),
      child: Text(SolutionsLocalizations.of(context).removeAll),
    ),
  );
}
// #enddocregion remove-all

// Exercise 19.2 ---------------------------------------------------------

// #docregion locale-store
/// Chapter 17's settings, plus the language chosen in the app.
class LocaleSettingsStore extends SettingsStore {
  LocaleSettingsStore([super.prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;
  static const _localeKey = 'locale';

  /// The saved language, or null to follow the device.
  Future<Locale?> locale() async {
    final tag = await _prefs.getString(_localeKey);
    if (tag == null) return null;
    // "es" or "pt-BR": the language, then the optional country.
    final [language, ...rest] = tag.split('-');
    return Locale(language, rest.isEmpty ? null : rest.first);
  }

  /// Null removes the saved value: "System language".
  Future<void> setLocale(Locale? locale) => locale == null
      ? _prefs.remove(_localeKey)
      : _prefs.setString(_localeKey, locale.toLanguageTag());

  @override
  Future<void> clear() async {
    await super.clear();
    await _prefs.remove(_localeKey);
  }
}
// #enddocregion locale-store

// #docregion remembered-app
/// Chapter 19's shop app, which saves the language the user picks.
/// [initialLocale] is read before runApp, so the first frame is
/// already in the right language:
///
///     final store = LocaleSettingsStore();
///     final locale = await store.locale();
///     runApp(RememberedLocaleApp(store: store, initialLocale: locale,
///         cart: cart));
class RememberedLocaleApp extends StatefulWidget {
  const RememberedLocaleApp({
    super.key,
    required this.store,
    required this.cart,
    this.initialLocale,
  });

  final LocaleSettingsStore store;
  final CartModel cart;
  final Locale? initialLocale;

  @override
  State<RememberedLocaleApp> createState() => _RememberedLocaleAppState();
}

class _RememberedLocaleAppState extends State<RememberedLocaleApp> {
  late Locale? _locale = widget.initialLocale;

  void _change(Locale? locale) {
    setState(() => _locale = locale); // the UI changes at once...
    unawaited(widget.store.setLocale(locale)); // ...and saved
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).cartTitle,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: _locale,
    theme: AppTheme.light,
    home: CartSummaryPage(cart: widget.cart, onLocaleChanged: _change),
  );
}
// #enddocregion remembered-app
