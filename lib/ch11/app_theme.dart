import 'package:material_ui/material_ui.dart';

import 'status_colors.dart';

// #docregion theme
/// The light and dark themes of the shop admin app.
abstract final class AppTheme {
  static const seed = Color(0xFF0B6BCB);

  // Built once. A ThemeData created inside build() would be recreated on
  // every rebuild.
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      // Merged with the default text theme: only the weight changes.
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarThemeData(
        centerTitle: false,
        backgroundColor: scheme.surfaceContainer,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: const InputDecorationThemeData(
        border: OutlineInputBorder(),
      ),
      extensions: [StatusColors.forBrightness(brightness)],
    );
  }
}
// #enddocregion theme
