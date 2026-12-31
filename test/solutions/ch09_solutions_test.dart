import 'package:fcr_code/solutions/ch09_solutions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('200 contacts; a tap shows the name', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ContactsScreen()));
    expect(sampleContacts, hasLength(200));
    expect(find.text('AA'), findsOneWidget); // Ada Ali's initials

    await tester.tap(find.text('Ada Brown'));
    await tester.pump();
    expect(find.widgetWithText(SnackBar, 'Ada Brown'), findsOneWidget);
  });

  testWidgets('the current letter stays pinned under the app bar', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SectionedContactsScreen()));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();

    final header = tester.getRect(find.byKey(const ValueKey('header-A')));
    final appBar = tester.getRect(find.byType(AppBar)); // inside it
    expect(header.top, appBar.bottom); // pinned, not scrolled away
    expect(find.text('Ada Ali'), findsNothing); // its rows did scroll
  });

  // #docregion paging-test
  testWidgets('scrolling near the end loads the next page once', (
    tester,
  ) async {
    final catalog = FakePagedCatalog(delay: const Duration(milliseconds: 100));
    tester.view.physicalSize = const Size(400, 800); // a phone: 2 columns
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: PagedCatalogPage(repository: catalog)),
    );
    await tester.pumpAndSettle();
    expect(catalog.requestedPages, [1]);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pump(); // the next page is on its way
    // The spinner was added below the end: scroll it into view.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    expect(catalog.requestedPages, [1, 2]); // not [1, 2, 2]
    await tester.scrollUntilVisible(find.text('Product 13'), 200);
    expect(find.text('Product 13'), findsOneWidget);
  });
  // #enddocregion paging-test

  testWidgets('a short last page ends the loading', (tester) async {
    final catalog = FakePagedCatalog(total: 15);
    tester.view.physicalSize = const Size(800, 3000); // everything fits
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: PagedCatalogPage(repository: catalog)),
    );
    await tester.pumpAndSettle();

    // The first page did not fill the screen, so the second loaded
    // without any scrolling; it had only 3 items, so there is no third.
    expect(catalog.requestedPages, [1, 2]);
    expect(find.text('Product 15'), findsOneWidget);
  });
}
