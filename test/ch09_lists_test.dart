import 'package:fcr_code/ch09/catalog_page.dart';
import 'package:fcr_code/ch09/cupertino_demo.dart';
import 'package:fcr_code/ch09/list_demo.dart';
import 'package:fcr_code/ch09/shop_shell.dart';
import 'package:fcr_code/ch09/table_demo.dart';
import 'package:fcr_code/ch09/tabs_demo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // #docregion lazy-test
  testWidgets('ListView.builder builds only the visible rows', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LongListDemo()));
    // 1,000 rows exist, but only the few on screen have been built.
    expect(tester.widgetList(find.byType(ListTile)).length, lessThan(20));
    expect(find.text('Order #2999'), findsNothing);

    // Two scrollables on screen (the chips and the list): scroll the list.
    await tester.scrollUntilVisible(
      find.text('Order #2999'),
      2000,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Order #2999'), findsOneWidget);
  });
  // #enddocregion lazy-test

  testWidgets('tapping a column header sorts the DataTable', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TablesDemo()));
    String firstCustomer() => tester
        .widget<Text>(
          find
              .descendant(
                of: find.byType(DataTable),
                matching: find.byType(Text),
              )
              .at(4), // after the 3 headers: first row, Order, then Customer
        )
        .data!;
    expect(firstCustomer(), 'Asha Verma'); // sorted by order number

    await tester.tap(find.text('Total'));
    await tester.pumpAndSettle();
    expect(firstCustomer(), 'Tom Becker'); // cheapest first

    await tester.tap(find.text('Total'));
    await tester.pumpAndSettle();
    expect(firstCustomer(), 'Mei Lin'); // most expensive first
  });

  testWidgets('NavigationBar switches pages; SnackBar undo works', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ShopShell()));
    expect(find.byType(FloatingActionButton), findsNothing);

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New order'));
    await tester.pumpAndSettle();
    expect(find.text('Order #1048 created'), findsOneWidget);
    expect(find.text('Walk-in customer'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Walk-in customer'), findsNothing);
  });

  testWidgets('tabs show the orders of each status', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OrderTabs()));
    expect(find.text('Asha Verma'), findsOneWidget); // open
    await tester.tap(find.text('Delivered'));
    await tester.pumpAndSettle();
    expect(find.text('Mei Lin'), findsOneWidget);
    expect(find.text('Asha Verma'), findsNothing);
  });

  testWidgets('a TabController listener updates the FAB', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ControlledTabs()));
    expect(find.byTooltip('Compose'), findsOneWidget);
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Compose'), findsNothing);
  });

  testWidgets('Cupertino tabs switch pages', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CupertinoShopDemo()));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
  });

  group('CatalogPage', () {
    Future<FakeCatalogRepository> pumpCatalog(
      WidgetTester tester, {
      int failures = 0,
    }) async {
      final repository = FakeCatalogRepository(
        delay: const Duration(milliseconds: 100),
        failures: failures,
      );
      await tester.pumpWidget(
        MaterialApp(home: CatalogPage(repository: repository)),
      );
      return repository;
    }

    // #docregion catalog-tests
    testWidgets('shows a spinner, then the products', (tester) async {
      await pumpCatalog(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(ProductTile), findsWidgets);
    });

    testWidgets('category chips and search filter the grid', (tester) async {
      await pumpCatalog(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Audio'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductTile), findsNWidgets(2));

      await tester.enterText(find.byType(SearchBar), 'no such product');
      await tester.pumpAndSettle();
      expect(find.text('No products match your search.'), findsOneWidget);
    });

    testWidgets('pull to refresh loads the products again', (tester) async {
      final repository = await pumpCatalog(tester);
      await tester.pumpAndSettle();
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(repository.calls, 2);
    });
    // #enddocregion catalog-tests

    testWidgets('an error offers a retry', (tester) async {
      await pumpCatalog(tester, failures: 1);
      await tester.pumpAndSettle();
      expect(find.text('Could not load products.'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductTile), findsWidgets);
    });

    testWidgets('adding to the cart updates the badge', (tester) async {
      await pumpCatalog(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add_shopping_cart).first);
      await tester.pump();
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Wireless Earbuds added'), findsOneWidget);
    });

    for (final size in const [
      Size(320, 640),
      Size(360, 760),
      Size(1024, 768),
    ]) {
      for (final textScale in const [1.0, 1.3]) {
        testWidgets('tiles fit at ${size.width.toInt()} px, '
            'text scale $textScale', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpCatalog(tester);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull); // no overflow errors
          expect(find.byType(ProductTile), findsWidgets);
        });
      }
    }
  });
}
