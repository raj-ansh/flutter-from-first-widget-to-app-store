// Run with: flutter run -t lib/ch21/main_with_reporting.dart
import 'package:material_ui/material_ui.dart';

import '../ch20/checkout_page.dart';
import 'app_log.dart';
import 'error_reporting.dart';

// #docregion main
void main() {
  setUpLogging();
  installErrorHandlers(LogCrashReporter());
  runApp(const MaterialApp(home: CheckoutDemo()));
}
// #enddocregion main
