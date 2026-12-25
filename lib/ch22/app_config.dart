import 'package:flutter/services.dart' show appBuildName, appBuildNumber;

// #docregion config
enum AppEnvironment { dev, staging, prod }

/// Settings that differ between builds of the same code.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiUrl,
    required this.debugTools,
  });

  /// Reads the values passed with --dart-define or --dart-define-from-file.
  /// They are constants: the compiler removes the code they switch off.
  factory AppConfig.fromEnvironment() => AppConfig(
    environment: AppEnvironment.values.byName(
      const String.fromEnvironment('APP_ENV', defaultValue: 'dev'),
    ),
    apiUrl: Uri.parse(
      const String.fromEnvironment(
        'API_URL',
        defaultValue: 'http://localhost:8080',
      ),
    ),
    debugTools: const bool.fromEnvironment('DEBUG_TOOLS', defaultValue: true),
  );

  final AppEnvironment environment;
  final Uri apiUrl;
  final bool debugTools;

  bool get isProduction => environment == AppEnvironment.prod;

  /// Problems that must stop a release build from starting.
  List<String> problems() => [
    if (isProduction && apiUrl.scheme != 'https')
      'production must use https, not ${apiUrl.scheme}',
    if (isProduction && apiUrl.host == 'localhost')
      'production cannot use localhost',
    if (isProduction && debugTools) 'production must not show debug tools',
  ];
}
// #enddocregion config

// #docregion version
/// The version from pubspec.yaml, or from --build-name and
/// --build-number, for example "1.4.0 (37)".
String appVersionLabel({
  String? name = appBuildName,
  String? number = appBuildNumber,
}) => switch ((name, number)) {
  (final name?, final number?) => '$name ($number)',
  (final name?, null) => name,
  _ => 'unknown version',
};
// #enddocregion version
