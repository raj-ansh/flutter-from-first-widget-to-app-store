import 'package:fcr_code/ch09/orders.dart';
import 'package:fcr_code/solutions/ch12_solutions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<String> variantFor(String asset, double devicePixelRatio) async {
  final key = await AssetImage(asset).obtainKey(
    ImageConfiguration(bundle: rootBundle, devicePixelRatio: devicePixelRatio),
  );
  return '${key.name} @${key.scale}x';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // #docregion variant-test
  test('a 1.5x device gets the 1.5x file once there is one', () async {
    // Chapter 12's logo has 1x, 2x and 3x files only.
    expect(
      await variantFor('assets/images/logo.png', 1.5),
      'assets/images/2.0x/logo.png @2.0x',
    );
    // The same logo with a 1.5x file added.
    expect(
      await variantFor('assets/solutions/logo.png', 1.5),
      'assets/solutions/1.5x/logo.png @1.5x',
    );
    // The other ratios are unaffected.
    expect(
      await variantFor('assets/solutions/logo.png', 2.0),
      'assets/solutions/2.0x/logo.png @2.0x',
    );
  });
  // #enddocregion variant-test

  group('Exercise 12.3', () {
    final manyOpen = [
      for (var i = 0; i < 8; i++)
        Order(
          id: 2000 + i,
          customer: 'Customer $i',
          items: 1,
          totalCents: 1000,
          status: OrderStatus.open,
        ),
    ];

    Future<void> show(WidgetTester tester, List<Order> orders) async {
      tester.view.physicalSize = const Size(1000, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(home: HandleStatusBoard(orders: orders)),
      );
    }

    // #docregion handle-test
    testWidgets('the handle drags at once, without a long press', (
      tester,
    ) async {
      await show(tester, sampleOrders);
      final handle = find.byKey(const ValueKey('handle-1042'));
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 50)); // no waiting
      await gesture.moveTo(
        tester.getCenter(find.text('Shipped (2)')) + const Offset(0, 150),
      );
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.text('Open (1)'), findsOneWidget);
      expect(find.text('Shipped (3)'), findsOneWidget);
    });

    testWidgets('dragging the card body scrolls the column', (tester) async {
      await show(tester, manyOpen);
      final column = find.byKey(const ValueKey('column-open'));
      final scrollable = find.descendant(
        of: column,
        matching: find.byType(Scrollable),
      );
      double offset() =>
          tester.state<ScrollableState>(scrollable).position.pixels;

      await tester.drag(find.text('#2001'), const Offset(0, -150));
      await tester.pumpAndSettle();

      expect(offset(), greaterThan(100));
      expect(find.text('Open (8)'), findsOneWidget); // nothing moved
    });
    // #enddocregion handle-test
  });

  group('Exercise 12.5', () {
    late List<List<Offset>>? signed;

    Future<void> show(WidgetTester tester) async {
      signed = null;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: SignaturePad(onDone: (strokes) => signed = strokes),
            ),
          ),
        ),
      );
    }

    /// Draws a stroke of [points] points, 5 pixels apart.
    Future<void> sign(WidgetTester tester, int points, {double y = 60}) async {
      final pad = tester.getTopLeft(find.byKey(const ValueKey('signature')));
      final gesture = await tester.startGesture(pad + Offset(40, y));
      for (var i = 0; i < points; i++) {
        // The first moves only get past the drag slop; after that, every
        // move adds one point.
        await gesture.moveBy(const Offset(5, 0));
      }
      await gesture.up();
      await tester.pump();
    }

    FilledButton done(WidgetTester tester) =>
        tester.widget(find.widgetWithText(FilledButton, 'Done'));

    // #docregion signature-test
    testWidgets('Done is enabled from 20 points on', (tester) async {
      await show(tester);
      expect(done(tester).onPressed, isNull);

      await sign(tester, 10);
      expect(done(tester).onPressed, isNull); // not enough yet

      await sign(tester, 15, y: 90); // a second stroke
      expect(done(tester).onPressed, isNotNull);

      await tester.tap(find.text('Done'));
      expect(signed, hasLength(2));
      expect(signed!.expand((s) => s).length, greaterThanOrEqualTo(20));
    });

    testWidgets('the strokes are painted as paths', (tester) async {
      await show(tester);
      await sign(tester, 25);
      expect(
        find.byKey(const ValueKey('signature')),
        paints..path(color: ThemeData().colorScheme.onSurface),
      );
    });

    testWidgets('Clear starts again', (tester) async {
      await show(tester);
      await sign(tester, 25);
      await tester.tap(find.text('Clear'));
      await tester.pump();

      expect(done(tester).onPressed, isNull);
      expect(find.byKey(const ValueKey('signature')), isNot(paints..path()));
    });
    // #enddocregion signature-test
  });
}
