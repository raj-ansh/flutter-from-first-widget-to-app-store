import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

// #docregion reporter
/// Where crashes go: Firebase Crashlytics, Sentry or your own server.
abstract interface class CrashReporter {
  void recordError(Object error, StackTrace? stack, {bool fatal = false});
}

/// Writes errors to the log, for development and tests.
class LogCrashReporter implements CrashReporter {
  final _log = Logger('crash');

  @override
  void recordError(Object error, StackTrace? stack, {bool fatal = false}) =>
      _log.severe(fatal ? 'fatal' : 'non-fatal', error, stack);
}
// #enddocregion reporter

// #docregion install
/// Routes every uncaught error to [reporter].
void installErrorHandlers(
  CrashReporter reporter, {
  bool friendlyErrorWidget = kReleaseMode,
}) {
  // 1. Errors that the framework catches: build, layout, paint and
  //    gesture callbacks.
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    previous?.call(details); // keep the console output in debug builds
    reporter.recordError(details.exception, details.stack, fatal: true);
  };

  // 2. Errors that nothing catches, for example in a Future that no one
  //    awaits.
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.recordError(error, stack, fatal: true);
    return true; // handled: do not print it again
  };

  // 3. What a widget that failed to build shows instead of itself.
  if (friendlyErrorWidget) {
    ErrorWidget.builder = (details) => const FriendlyErrorBox();
  }
}
// #enddocregion install

/// Replaces the red error box in release builds.
class FriendlyErrorBox extends StatelessWidget {
  const FriendlyErrorBox({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        'Something went wrong.',
        textDirection: TextDirection.ltr,
        style: TextStyle(color: Color(0xFF666666), fontSize: 14),
      ),
    ),
  );
}
