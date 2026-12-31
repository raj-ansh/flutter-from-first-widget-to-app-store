import 'package:material_ui/material_ui.dart';

import '../ch06/product.dart';
import '../ch11/app_theme.dart';
import '../ch14/cart_model.dart';
import '../l10n/app_localizations.dart';
import 'cart_summary_page.dart';

// #docregion contrast
/// Used when the user asks the system for more contrast (iOS "Increase
/// contrast"; Android's high-contrast text is handled by the system).
final highContrastLight = _highContrast(Brightness.light);
final highContrastDark = _highContrast(Brightness.dark);

ThemeData _highContrast(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppTheme.seed,
    brightness: brightness,
    contrastLevel: 1, // -1 (reduced) .. 0 (standard) .. 1 (high)
  ),
);
// #enddocregion contrast

// #docregion app
/// The shop's cart in English, Spanish or Arabic. A null locale follows
/// the device's language settings.
class LocalizedShopApp extends StatefulWidget {
  const LocalizedShopApp({
    super.key,
    required this.cart,
    this.locale,
    this.today,
  });

  final CartModel cart;
  final Locale? locale;
  final DateTime? today; // fixed in tests; null means now

  @override
  State<LocalizedShopApp> createState() => _LocalizedShopAppState();
}

class _LocalizedShopAppState extends State<LocalizedShopApp> {
  late Locale? _locale = widget.locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    // The title is localized too, so it needs a context below the app.
    onGenerateTitle: (context) => AppLocalizations.of(context).cartTitle,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: _locale,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    highContrastTheme: highContrastLight,
    highContrastDarkTheme: highContrastDark,
    home: CartSummaryPage(
      cart: widget.cart,
      onLocaleChanged: (locale) => setState(() => _locale = locale),
      today: widget.today,
    ),
  );
}
// #enddocregion app

/// The catalog entry: a cart with three products.
class LocalizedShopDemo extends StatefulWidget {
  const LocalizedShopDemo({super.key});

  @override
  State<LocalizedShopDemo> createState() => _LocalizedShopDemoState();
}

class _LocalizedShopDemoState extends State<LocalizedShopDemo> {
  final _cart = sampleCart();

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LocalizedShopApp(cart: _cart);
}

/// Earbuds x1, keyboard x2, water bottle x1.
CartModel sampleCart() => CartModel()
  ..setQuantity(sampleProducts[0], 1)
  ..setQuantity(sampleProducts[1], 2)
  ..setQuantity(sampleProducts[2], 1);
