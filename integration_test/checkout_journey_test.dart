// Runs the real app on a device or emulator:
//   flutter test integration_test/checkout_journey_test.dart
// #docregion journey
import 'package:fcr_code/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Connects the tests to the device and reports results to the host.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pay for the sample cart from the example browser', (
    tester,
  ) async {
    app.main(); // the same entry point as `flutter run`
    await tester.pumpAndSettle();

    // The example list is long: scroll until the entry is built.
    final entry = find.text('Checkout with a fake payment provider');
    await tester.scrollUntilVisible(entry, 300);
    await tester.tap(entry);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('card')),
      '4242 4242 4242 4242',
    );
    await tester.tap(find.text('Pay \$257.49'));
    await tester.pumpAndSettle(); // waits for the provider's real delay

    expect(find.text('Payment received'), findsOneWidget);
    expect(find.text('TX-1'), findsOneWidget);
  });
}
// #enddocregion journey
