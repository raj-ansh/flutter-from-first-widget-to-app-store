import 'package:fcr_code/ch01/hello_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('HelloFlutterApp shows the greeting', (tester) async {
    await tester.pumpWidget(const HelloFlutterApp());
    expect(find.text('My first Flutter app'), findsOneWidget);
    expect(find.text('Hello, Flutter!'), findsOneWidget);
  });
}
