import 'package:fcr_code/ch06/product.dart';
import 'package:fcr_code/ch14/cart_model.dart';
import 'package:fcr_code/l10n/app_localizations.dart';
import 'package:fcr_code/solutions/ch19_solutions.dart';
import 'package:fcr_code/solutions/l10n/solutions_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

CartModel threeItems() => CartModel()
  ..setQuantity(sampleProducts[0], 1)
  ..setQuantity(sampleProducts[1], 2);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('Exercise 19.1', () {
    Future<CartModel> show(WidgetTester tester, Locale locale) async {
      final cart = threeItems();
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            ...SolutionsLocalizations.localizationsDelegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: SolutionsLocalizations.supportedLocales,
          home: Scaffold(
            appBar: AppBar(actions: [RemoveAllButton(cart: cart)]),
          ),
        ),
      );
      return cart;
    }

    // #docregion remove-all-test
    testWidgets('the dialog in Arabic, with large enough buttons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final cart = await show(tester, const Locale('ar'));

      await tester.tap(find.text('إزالة الكل'));
      await tester.pumpAndSettle();
      expect(find.text('هل تريد إزالة كل شيء؟'), findsOneWidget);
      // Three items: the "few" form, with Arabic text around the number.
      expect(find.text('ستتم إزالة 3 منتجات من سلتك.'), findsOneWidget);
      expect(find.text('الإلغاء'), findsOneWidget); // from Flutter itself

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.tap(find.text('إزالة'));
      await tester.pumpAndSettle();
      expect(cart.isEmpty, isTrue);
      expect(find.text('تمت إزالة 3 منتجات'), findsOneWidget);
      handle.dispose();
    });
    // #enddocregion remove-all-test

    testWidgets('Cancel keeps the cart', (tester) async {
      final cart = await show(tester, const Locale('en'));
      await tester.tap(find.text('Remove all'));
      await tester.pumpAndSettle();
      expect(
        find.text('All 3 items will be removed from your cart.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(cart.count, 3);
    });
  });

  group('Exercise 19.2', () {
    // #docregion locale-test
    testWidgets('the chosen language survives a restart', (tester) async {
      final store = LocaleSettingsStore();
      await tester.pumpWidget(
        RememberedLocaleApp(store: store, cart: threeItems()),
      );
      await tester.tap(find.byIcon(Icons.translate));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Español'));
      await tester.pumpAndSettle();
      expect(find.text('Tu carrito'), findsOneWidget);

      // Restart: read the saved value first, as main() does.
      final saved = await LocaleSettingsStore().locale();
      expect(saved, const Locale('es'));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RememberedLocaleApp(
          store: LocaleSettingsStore(),
          cart: threeItems(),
          initialLocale: saved,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tu carrito'), findsOneWidget);
    });

    test('"System language" removes the saved value', () async {
      final store = LocaleSettingsStore();
      await store.setLocale(const Locale('ar'));
      await store.setLocale(null);
      expect(await store.locale(), isNull);
    });
    // #enddocregion locale-test

    test('a language with a country comes back whole', () async {
      final store = LocaleSettingsStore();
      await store.setLocale(const Locale('pt', 'BR'));
      expect(await store.locale(), const Locale('pt', 'BR'));
    });
  });

  // #docregion french-test
  // Written before app_fr.arb existed: it failed, then the translation
  // made it pass.
  test('French uses "one" for 0 and 1, "other" from 2', () async {
    final fr = await SolutionsLocalizations.delegate.load(const Locale('fr'));
    expect(fr.itemsRemoved(0), '0 article retiré');
    expect(fr.itemsRemoved(1), '1 article retiré');
    expect(fr.itemsRemoved(2), '2 articles retirés');
    // English is different: zero takes the plural.
    final en = await SolutionsLocalizations.delegate.load(const Locale('en'));
    expect(en.itemsRemoved(0), '0 items removed');
  });
  // #enddocregion french-test
}
