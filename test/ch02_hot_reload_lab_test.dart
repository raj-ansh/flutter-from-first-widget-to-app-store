import 'package:fcr_code/ch02/hot_reload_lab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tapping the button increments the counter', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HotReloadLab()));
    expect(find.text('Taps: 0'), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    expect(find.text('Taps: 1'), findsOneWidget);
  });
}
