import 'dart:convert';

import 'package:fcr_code/ch12/assets_demo.dart';
import 'package:fcr_code/ch12/gesture_lab.dart';
import 'package:fcr_code/ch12/sales_chart.dart';
import 'package:fcr_code/ch12/status_board.dart';
import 'package:fcr_code/ch12/store_map_viewer.dart';
import 'package:fcr_code/ch12/swipe_orders.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Serves one product from memory, and everything else from the real bundle.
class FakeProductsBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key != productsAsset) return rootBundle.load(key);
    final json =
        '[{"id": "t1", "name": "Test Lamp", '
        '"priceCents": 1000, "category": "Home"}]';
    return ByteData.sublistView(utf8.encode(json));
  }
}

double textWidth(TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: 'Shop admin dashboard', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('assets', () {
    // #docregion variant-test
    test('AssetImage picks the variant for the pixel ratio', () async {
      Future<String> variantFor(double devicePixelRatio) async {
        final key = await const AssetImage('assets/images/logo.png').obtainKey(
          ImageConfiguration(
            bundle: rootBundle,
            devicePixelRatio: devicePixelRatio,
          ),
        );
        return '${key.name} @${key.scale}x';
      }

      expect(await variantFor(1.0), 'assets/images/logo.png @1.0x');
      expect(await variantFor(2.0), 'assets/images/2.0x/logo.png @2.0x');
      expect(await variantFor(3.0), 'assets/images/3.0x/logo.png @3.0x');
      // Between two variants, the nearest one is used.
      expect(await variantFor(2.625), 'assets/images/3.0x/logo.png @3.0x');
    });
    // #enddocregion variant-test

    test('bundled products are read from JSON', () async {
      final products = await loadBundledProducts(rootBundle);
      expect(products.map((p) => p.name), contains('Desk Organizer'));
      expect(products, hasLength(4));
    });

    test('a malformed product is rejected', () {
      expect(
        () => productFromJson({'id': 'x', 'name': 'No price'}),
        throwsFormatException,
      );
    });

    testWidgets('DefaultAssetBundle lets a test replace the data', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DefaultAssetBundle(
            bundle: FakeProductsBundle(),
            child: const AssetsDemo(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Test Lamp'), findsOneWidget);
    });

    test('the font license is registered', () async {
      registerFontLicenses();
      addTearDown(LicenseRegistry.reset);
      final licenses = await LicenseRegistry.licenses.toList();
      final archivo = licenses.where(
        (entry) => entry.packages.contains('Archivo font'),
      );
      expect(archivo, hasLength(1));
      expect(
        archivo.single.paragraphs.first.text,
        contains('The Archivo Project Authors'),
      );
    });

    test('fontWeight selects the weight of the variable font', () async {
      final loader = FontLoader('Archivo')
        ..addFont(rootBundle.load('assets/fonts/Archivo.ttf'));
      await loader.load();
      const base = TextStyle(fontFamily: 'Archivo', fontSize: 20);

      final thin = textWidth(base.copyWith(fontWeight: FontWeight.w100));
      final regular = textWidth(base);
      final black = textWidth(base.copyWith(fontWeight: FontWeight.w900));
      expect(thin, lessThan(regular));
      expect(regular, lessThan(black));
      // The same as setting the weight axis directly.
      expect(
        textWidth(
          base.copyWith(fontVariations: [const FontVariation.weight(900)]),
        ),
        black,
      );
      // Other axes need FontVariation.
      expect(
        textWidth(
          base.copyWith(fontVariations: [const FontVariation.width(62)]),
        ),
        lessThan(regular * 0.8),
      );
    });
  });

  group('gestures', () {
    String log(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('gesture-log'))).data!;

    // #docregion double-tap-test
    testWidgets('onDoubleTap delays onTap', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: GestureLab()));
      final initial = log(tester);

      await tester.tap(find.text('Drag me'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(log(tester), initial); // still waiting for a second tap

      await tester.pump(kDoubleTapTimeout);
      expect(log(tester), 'Tap');
    });
    // #enddocregion double-tap-test

    testWidgets('double tap, long press and drag', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: GestureLab()));
      final box = find.text('Drag me');

      await tester.tap(box);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(box);
      await tester.pumpAndSettle();
      expect(log(tester), 'Double tap');

      await tester.longPress(box);
      await tester.pumpAndSettle();
      expect(log(tester), 'Long press');

      final before = tester.getCenter(box);
      await tester.drag(box, const Offset(100, 0));
      await tester.pumpAndSettle();
      expect(tester.getCenter(box).dx - before.dx, greaterThan(50));
      expect(log(tester), startsWith('Released at'));
    });
  });

  group('Dismissible', () {
    testWidgets('swipe right archives, with undo', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SwipeOrdersPage()));
      await tester.drag(find.text('Asha Verma'), const Offset(500, 0));
      await tester.pumpAndSettle();
      expect(find.text('Asha Verma'), findsNothing);
      expect(find.text('Order #1042 archived'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Asha Verma'), findsOneWidget);
    });

    testWidgets('swipe left asks before deleting', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SwipeOrdersPage()));
      await tester.drag(find.text('Asha Verma'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('Delete order #1042?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Asha Verma'), findsOneWidget);

      await tester.drag(find.text('Asha Verma'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Asha Verma'), findsNothing);
      expect(find.text('Order #1042 deleted'), findsOneWidget);
    });

    testWidgets('an item that stays in the list is an error', (tester) async {
      var archived = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              appBar: AppBar(title: Text('Archived: $archived')),
              body: ListView(
                children: [
                  Dismissible(
                    key: const ValueKey(1),
                    // Counts the item, but forgets to remove it.
                    onDismissed: (_) => setState(() => archived++),
                    child: const ListTile(title: Text('Stays')),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Stays'), const Offset(500, 0));
      await tester.pumpAndSettle();
      expect(
        '${tester.takeException()}',
        contains('A dismissed Dismissible widget is still part of the tree.'),
      );
    });
  });

  group('drag and drop', () {
    testWidgets('long-press and drag moves an order', (tester) async {
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: StatusBoard()));
      expect(find.text('Open (2)'), findsOneWidget);
      expect(find.text('Shipped (2)'), findsOneWidget);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('#1042')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveTo(
        tester.getCenter(find.text('Shipped (2)')) + const Offset(0, 150),
      );
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.text('Open (1)'), findsOneWidget);
      expect(find.text('Shipped (3)'), findsOneWidget);
    });

    testWidgets('the menu moves an order without dragging', (tester) async {
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: StatusBoard()));

      await tester.tap(find.byTooltip('Move order #1043'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move to Delivered'));
      await tester.pumpAndSettle();
      expect(find.text('Shipped (1)'), findsOneWidget);
      expect(find.text('Delivered (3)'), findsOneWidget);
    });
  });

  testWidgets('double tap zooms around the tapped point', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StoreMapViewer()));
    final viewer = find.byType(InteractiveViewer);
    final controller = tester
        .widget<InteractiveViewer>(viewer)
        .transformationController!;
    final topLeft = tester.getTopLeft(viewer);
    const local = Offset(200, 150);

    await tester.tapAt(topLeft + local);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(topLeft + local);
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), StoreMapViewer.zoom);
    // The point under the finger has not moved.
    final scene = controller.toScene(local);
    expect(scene.dx, moreOrLessEquals(local.dx));
    expect(scene.dy, moreOrLessEquals(local.dy));

    await tester.tap(find.byTooltip('Reset zoom'));
    await tester.pump();
    expect(controller.value, Matrix4.identity());
  });

  group('custom painting', () {
    test('barAt maps a position to a bar', () {
      const size = Size(700, 200);
      expect(SalesChartPainter.barAt(const Offset(50, 100), size, 7), 0);
      expect(SalesChartPainter.barAt(const Offset(650, 10), size, 7), 6);
      expect(SalesChartPainter.barAt(const Offset(-1, 10), size, 7), isNull);
      expect(SalesChartPainter.barAt(const Offset(701, 10), size, 7), isNull);
      expect(SalesChartPainter.barAt(const Offset(50, 201), size, 7), isNull);
    });

    test('shouldRepaint only when the picture changes', () {
      SalesChartPainter painter({int? selected}) => SalesChartPainter(
        sales: weekSales,
        barColor: Colors.blue,
        selectedColor: Colors.indigo,
        labelStyle: const TextStyle(),
        textDirection: TextDirection.ltr,
        selected: selected,
      );
      expect(painter().shouldRepaint(painter()), isFalse);
      expect(painter(selected: 2).shouldRepaint(painter()), isTrue);

      SparklinePainter line(List<double> values) =>
          SparklinePainter(values: values, color: Colors.blue);
      expect(line([1, 2]).shouldRepaint(line([1, 2])), isFalse);
      expect(line([1, 3]).shouldRepaint(line([1, 2])), isTrue);
    });

    testWidgets('tapping a bar shows its value', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SalesChartPage()));
      final chart = find.descendant(
        of: find.byType(SalesChart),
        matching: find.byType(CustomPaint),
      );
      final rect = tester.getRect(chart);
      final slot = rect.width / weekSales.length;
      await tester.tapAt(Offset(rect.left + slot * 5.5, rect.bottom - 40));
      await tester.pump();
      expect(find.text('Sat: \$1683.00'), findsOneWidget);

      // #docregion paints-test
      final scheme = Theme.of(tester.element(chart)).colorScheme;
      expect(
        tester.renderObject(chart),
        paints
          ..rrect(color: scheme.primaryContainer) // Mon
          ..rrect(color: scheme.primaryContainer) // Tue
          ..rrect(color: scheme.primaryContainer) // Wed
          ..rrect(color: scheme.primaryContainer) // Thu
          ..rrect(color: scheme.primaryContainer) // Fri
          ..rrect(color: scheme.primary) // Sat, selected
          ..rrect(color: scheme.primaryContainer) // Sun
          ..line(),
      );
      // #enddocregion paints-test
    });

    testWidgets('the chart has a description for screen readers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(const MaterialApp(home: SalesChartPage()));
      expect(
        find.bySemanticsLabel(RegExp(r'^Sales per day: Mon \$842\.50, ')),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });
}
