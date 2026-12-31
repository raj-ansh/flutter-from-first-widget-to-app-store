// Appendix E, Exercise 21.4: leak tracking for Chapter 13's onboarding.
// #docregion onboarding-leak
import 'package:fcr_code/ch13/onboarding.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the onboarding disposes its animations', (tester) async {
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(home: OnboardingFlow(onFinished: () => finished = true)),
    );
    // Visit every page, so that every page's controller is created.
    for (var i = 0; i < onboardingPages.length; i++) {
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
    }
    expect(finished, isTrue);
    // Replace the flow, so that its State objects are disposed.
    await tester.pumpWidget(const SizedBox());
  });
}
// #enddocregion onboarding-leak
