import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

// #docregion setup
/// Sends every log record to DevTools' Logging view.
///
/// Debug and profile builds log everything; release builds keep only
/// warnings and errors.
void setUpLogging({Level? level, void Function(LogRecord)? onRecord}) {
  Logger.root.level = level ?? (kReleaseMode ? Level.WARNING : Level.ALL);
  Logger.root.onRecord.listen(
    onRecord ??
        (record) => developer.log(
          record.message,
          time: record.time,
          level: record.level.value,
          name: record.loggerName,
          error: record.error,
          stackTrace: record.stackTrace,
        ),
  );
}
// #enddocregion setup

// #docregion use
final _log = Logger('shop.checkout');

void logPayment(int amountCents, String card, List<String> items) {
  // Never log a card number, token or password.
  _log.info('charging $amountCents cents to ${maskCard(card)}');
  // The closure runs only when FINE records are kept.
  _log.fine(() => 'items: ${items.join(', ')}');
}
// #enddocregion use

// #docregion mask
/// Keeps only the last four digits: 4242 4242 4242 4242 → •••• 4242.
String maskCard(String card) {
  final digits = card.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 4) return '••••';
  return '•••• ${digits.substring(digits.length - 4)}';
}
// #enddocregion mask
