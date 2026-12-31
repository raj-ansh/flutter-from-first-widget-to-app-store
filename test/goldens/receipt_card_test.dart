// #docregion golden
@Tags(['golden'])
library;

import 'package:fcr_code/ch11/app_theme.dart';
import 'package:fcr_code/ch20/checkout_service.dart';
import 'package:fcr_code/ch20/receipt_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final receipt = Receipt(
    reference: 'TX-1',
    amountCents: 25749,
    itemCount: 4,
    paidAt: DateTime(2026, 12, 23, 14, 30),
  );

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('receipt card, $name theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: Scaffold(
            body: Center(
              // The golden is cropped to this boundary.
              child: RepaintBoundary(
                child: SizedBox(
                  width: 320,
                  child: ReceiptCard(receipt: receipt),
                ),
              ),
            ),
          ),
        ),
      );

      await expectLater(
        find.byType(ReceiptCard),
        matchesGoldenFile('receipt_card_$name.png'),
      );
    });
  }
}
// #enddocregion golden
