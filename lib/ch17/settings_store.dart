import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// #docregion store
/// Small user settings, kept as key-value pairs on the device.
class SettingsStore {
  SettingsStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  // Keys in one place: a typo in a key silently loses the value.
  static const _themeKey = 'theme_mode';
  static const _onboardedKey = 'onboarding_done';

  /// The saved theme mode, or [ThemeMode.system] if none (or an unknown
  /// value from an older or newer version of the app) is saved.
  Future<ThemeMode> themeMode() async {
    final name = await _prefs.getString(_themeKey);
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name); // "dark", not an index

  Future<bool> onboardingDone() async =>
      await _prefs.getBool(_onboardedKey) ?? false;

  Future<void> setOnboardingDone() => _prefs.setBool(_onboardedKey, true);

  /// Forgets everything this class saved, for example on sign-out.
  Future<void> clear() => _prefs.clear(allowList: {_themeKey, _onboardedKey});
}
// #enddocregion store

// #docregion settings
/// The settings the UI listens to. Loaded once at startup, then kept in
/// memory; every change is saved in the background.
class AppSettings extends ChangeNotifier {
  AppSettings(this._store);

  final SettingsStore _store;
  ThemeMode _themeMode = ThemeMode.system;
  bool _onboardingDone = false;

  ThemeMode get themeMode => _themeMode;
  bool get onboardingDone => _onboardingDone;

  Future<void> load() async {
    _themeMode = await _store.themeMode();
    _onboardingDone = await _store.onboardingDone();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode; // update the UI at once...
    notifyListeners();
    await _store.setThemeMode(mode); // ...and save
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    notifyListeners();
    await _store.setOnboardingDone();
  }
}
// #enddocregion settings
