import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/solutions/ch07_solutions.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a very long name ellipsizes instead of overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final name = 'Maximiliana ' * 6;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileHeader(name: name, jobTitle: 'Engineer', onEdit: () {}),
        ),
      ),
    );

    expect(tester.takeException(), isNull); // no overflow error
    final paragraph = tester.renderObject<RenderParagraph>(find.text(name));
    expect(paragraph.didExceedMaxLines, isTrue); // the text was cut
    expect(find.text('Edit'), findsOneWidget);
  });

  // #docregion min-height-test
  testWidgets('ConstrainedBox gives a small child a minimum height', (
    tester,
  ) async {
    await tester.pumpWidget(
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: const SizedBox(width: 10, height: 10, key: ValueKey('small')),
        ),
      ),
    );

    final size = tester.getSize(find.byKey(const ValueKey('small')));
    expect(size.height, 48); // the 10 asked for was overridden
    expect(size.width, 10); // no minimum width: unchanged
  });
  // #enddocregion min-height-test

  // #docregion breakpoints-test
  group('ResponsiveProductPage', () {
    final product = sampleProducts.first;

    Future<void> pumpAt(WidgetTester tester, double width) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(home: ResponsiveProductPage(product: product)),
      );
    }

    Rect rectOf(WidgetTester tester, Finder finder) =>
        tester.getRect(finder.first);

    testWidgets('one column below 700', (tester) async {
      await pumpAt(tester, 400);
      final image = rectOf(tester, find.byType(AspectRatio));
      final price = rectOf(tester, find.text(product.formattedPrice));
      expect(price.top, greaterThan(image.bottom));
      expect(find.byKey(const ValueKey('categories')), findsNothing);
    });

    testWidgets('two columns from 700', (tester) async {
      await pumpAt(tester, 900);
      final image = rectOf(tester, find.byType(AspectRatio));
      final price = rectOf(tester, find.text(product.formattedPrice));
      expect(price.left, greaterThan(image.right));
      expect(find.byKey(const ValueKey('categories')), findsNothing);
    });

    testWidgets('three panes from 1200', (tester) async {
      await pumpAt(tester, 1300);
      final list = rectOf(tester, find.byKey(const ValueKey('categories')));
      final image = rectOf(tester, find.byType(AspectRatio));
      final price = rectOf(tester, find.text(product.formattedPrice));
      expect(image.left, greaterThan(list.right));
      expect(price.left, greaterThan(image.right));
    });
  });
  // #enddocregion breakpoints-test
}
