import 'dart:convert';
import 'dart:io';

import 'package:fcr_code/ch14/cart_model.dart';
import 'package:fcr_code/ch19/cart_summary_page.dart';
import 'package:fcr_code/ch19/localized_app.dart';
import 'package:fcr_code/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('messages', () {
    // #docregion plural-test
    test('every language gets its own plural forms', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final ar = lookupAppLocalizations(const Locale('ar'));

      expect([0, 1, 2].map(en.cartItemCount), [
        'Your cart is empty',
        '1 item',
        '2 items',
      ]);
      // Arabic: zero, one, two, few (3-10), many (11-99), other (100+).
      expect([0, 1, 2, 3, 11, 100].map(ar.cartItemCount), [
        'السلة فارغة',
        'منتج واحد',
        'منتجان',
        '3 منتجات',
        '11 منتجًا',
        '100 منتج',
      ]);
    });
    // #enddocregion plural-test

    test('select falls back to other for unknown values', () {
      final es = lookupAppLocalizations(const Locale('es'));
      expect(es.orderStatus('shipped'), 'Enviado');
      expect(es.orderStatus('lost'), 'Desconocido');
    });

    // #docregion format-test
    test('money and dates follow the language', () async {
      // Outside a widget tree nothing loads date names: do it here.
      await initializeDateFormatting();
      final en = lookupAppLocalizations(const Locale('en'));
      final es = lookupAppLocalizations(const Locale('es'));
      final wednesday = DateTime(2026, 12, 30);

      expect(en.cartTotal(1234.5), r'Total: $1,234.50');
      expect(es.cartTotal(1234.5), 'Total: 1.234,50\u00a0\$');
      expect(en.deliveryEstimate(wednesday), 'Arrives Wed, Dec 30');
      expect(es.deliveryEstimate(wednesday), 'Llega el mié, 30 dic');
    });
    // #enddocregion format-test

    // #docregion arb-test
    test('every ARB file translates every message', () {
      Map<String, dynamic> read(String code) =>
          jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
              as Map<String, dynamic>;
      Set<String> messages(Map<String, dynamic> arb) =>
          arb.keys.where((key) => !key.startsWith('@')).toSet();

      final template = messages(read('en'));
      for (final code in ['es', 'ar']) {
        expect(messages(read(code)), template, reason: 'app_$code.arb');
      }
    });
    // #enddocregion arb-test
  });

  group('cart page', () {
    late CartModel cart;
    setUp(() => cart = sampleCart());
    tearDown(() => cart.dispose());

    Future<void> pumpCart(
      WidgetTester tester, {
      Locale? locale,
      DateTime? today,
    }) async {
      await tester.pumpWidget(
        LocalizedShopApp(cart: cart, locale: locale, today: today),
      );
      await tester.pumpAndSettle();
    }

    // #docregion locale-test
    testWidgets('switching to Spanish translates the whole page', (
      tester,
    ) async {
      await pumpCart(tester, locale: const Locale('en'));
      expect(find.text('4 items'), findsOneWidget);

      await tester.tap(find.byTooltip('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Español'));
      await tester.pumpAndSettle();

      expect(find.text('Tu carrito'), findsOneWidget);
      expect(find.text('4 artículos'), findsOneWidget);
      expect(find.text('Total: 257,49\u00a0\$'), findsOneWidget);
      expect(find.text('Finalizar compra'), findsOneWidget);
    });

    testWidgets('Arabic lays the page out right to left', (tester) async {
      await pumpCart(tester, locale: const Locale('ar'));

      final context = tester.element(find.byType(CartSummaryPage));
      expect(Directionality.of(context), TextDirection.rtl);
      // The product name starts at the right; the buttons move left.
      final name = tester.getTopRight(find.text('Wireless Earbuds'));
      final plus = tester.getCenter(
        find.byTooltip('زيادة كمية Wireless Earbuds'),
      );
      expect(name.dx, greaterThan(400));
      expect(plus.dx, lessThan(200));
    });
    // #enddocregion locale-test

    // #docregion digits-test
    testWidgets('in the app, Arabic dates use Arabic-Indic digits', (
      tester,
    ) async {
      await pumpCart(
        tester,
        locale: const Locale('ar'),
        today: DateTime(2026, 12, 27),
      );
      // Flutter's delegates load their own date data for Arabic.
      expect(find.text('موعد الوصول: الأربعاء، ٣٠ ديسمبر'), findsOneWidget);
      // The total is formatted by intl's number data: Western digits.
      expect(find.text('الإجمالي: \u200f257.49\u00a0\$'), findsOneWidget);
    });
    // #enddocregion digits-test

    testWidgets('the device language is used when none is chosen', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const [
        Locale('fr'), // not supported: skipped
        Locale('es', 'MX'),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpCart(tester);

      expect(find.text('Tu carrito'), findsOneWidget);
    });

    // #docregion semantics-test
    testWidgets('screen readers get labels, buttons and one node per line', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpCart(tester, locale: const Locale('en'));

      expect(
        tester.getSemantics(
          find.byTooltip('Increase quantity of Wireless Earbuds'),
        ),
        isSemantics(
          tooltip: 'Increase quantity of Wireless Earbuds',
          isButton: true,
          hasTapAction: true,
        ),
      );
      // The texts of a line form one leaf node; the buttons are their own.
      final line = tester.getSemantics(find.text('Wireless Earbuds'));
      expect(line.label, 'Wireless Earbuds\nQuantity: 1\n\$49.99');
      expect(line.childrenCount, 0);
      expect(
        tester.getSemantics(find.text('4 items')),
        isSemantics(isHeader: true),
      );
      semantics.dispose();
    });

    testWidgets('the page meets the accessibility guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpCart(tester, locale: const Locale('en'));

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
    // #enddocregion semantics-test

    // #docregion scale-test
    testWidgets('large text fits without overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpCart(tester, locale: const Locale('en'));

      expect(tester.takeException(), isNull); // no "RenderFlex overflowed"
      expect(find.text('Check out'), findsOneWidget);
    });
    // #enddocregion scale-test

    testWidgets('the high-contrast theme is used when asked for', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpCart(tester, locale: const Locale('en'));

      final context = tester.element(find.byType(CartSummaryPage));
      expect(
        Theme.of(context).colorScheme.primary,
        highContrastLight.colorScheme.primary,
      );
    });

    testWidgets('the total changes as quantities change', (tester) async {
      await pumpCart(tester, locale: const Locale('en'));
      await tester.tap(find.byTooltip('Decrease quantity of Wireless Earbuds'));
      await tester.pumpAndSettle();

      expect(find.text('3 items'), findsOneWidget);
      expect(find.text(r'Total: $207.50'), findsOneWidget);
    });
  });

  // #docregion bad-test
  testWidgets('an unlabeled icon button fails the label guideline', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {}, // no tooltip: a screen reader says "Button"
            ),
          ),
        ),
      ),
    );

    await expectLater(tester, doesNotMeetGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
  // #enddocregion bad-test
}
