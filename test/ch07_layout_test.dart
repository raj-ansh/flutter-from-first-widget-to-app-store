import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/ch07/custom_layout_demo.dart';
import 'package:fcr_code/ch07/product_detail_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Places [child] at the top-left of a fixed-size area.
Widget area(Widget child, {double width = 400, double height = 400}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, height: height, child: child),
      ),
    );

void main() {
  // #docregion constraints-tests
  testWidgets('a child of a tight parent must take the parent size', (
    tester,
  ) async {
    // SizedBox(400x400) gives its child tight constraints, so the inner
    // 50x50 request is ignored.
    await tester.pumpWidget(
      area(const SizedBox(key: Key('inner'), width: 50, height: 50)),
    );
    expect(
      tester.getSize(find.byKey(const Key('inner'))),
      const Size(400, 400),
    );
  });

  testWidgets('Center loosens constraints so the child can be smaller', (
    tester,
  ) async {
    await tester.pumpWidget(
      area(
        const Center(child: SizedBox(key: Key('inner'), width: 50, height: 50)),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('inner'))), const Size(50, 50));
  });

  testWidgets('Expanded children share the remaining space by flex', (
    tester,
  ) async {
    await tester.pumpWidget(
      area(
        const Row(
          children: [
            SizedBox(width: 100),
            Expanded(child: SizedBox(key: Key('one'))),
            Expanded(flex: 2, child: SizedBox(key: Key('two'))),
          ],
        ),
        width: 400,
      ),
    );
    expect(tester.getSize(find.byKey(const Key('one'))).width, 100);
    expect(tester.getSize(find.byKey(const Key('two'))).width, 200);
  });
  // #enddocregion constraints-tests

  testWidgets('LabelValueRow stacks the value when it does not fit', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 200,
            child: LabelValueRow(
              label: 'Delivery address',
              value: 'A long value',
            ),
          ),
        ),
      ),
    );
    final label = tester.getTopLeft(find.text('Delivery address'));
    final value = tester.getTopLeft(find.text('A long value'));
    expect(value.dy, greaterThan(label.dy)); // on the next line
  });

  testWidgets('ProductDetailPage switches to two columns on wide screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: ProductDetailPage(product: sampleProducts.first)),
    );
    final image = tester.getRect(find.byType(AspectRatio).first);
    final price = tester.getRect(
      find.text(sampleProducts.first.formattedPrice),
    );
    expect(price.left, greaterThan(image.right)); // side by side

    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    final narrowImage = tester.getRect(find.byType(AspectRatio).first);
    final narrowPrice = tester.getRect(
      find.text(sampleProducts.first.formattedPrice),
    );
    expect(narrowPrice.top, greaterThan(narrowImage.bottom)); // stacked
  });
}
