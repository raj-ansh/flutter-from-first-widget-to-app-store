// Produces the app screenshots used as figures in the book.
//
// Run from the project folder:
//   flutter test tool/screenshots --update-goldens \
//     --dart-define=FONTS_DIR=<flutter>/bin/cache/artifacts/material_fonts
//
// The images are written to book/assets/screenshots.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fcr_code/ch08/registration_page.dart';
import 'package:fcr_code/ch09/catalog_page.dart';
import 'package:fcr_code/ch11/app_theme.dart';
import 'package:fcr_code/ch11/shop_admin/appearance_page.dart';
import 'package:fcr_code/ch11/shop_admin/shop_admin_app.dart';
import 'package:fcr_code/ch12/sales_chart.dart';
import 'package:fcr_code/ch13/onboarding.dart';
import 'package:fcr_code/ch14/provider_shop.dart';
import 'package:fcr_code/ch17/json_file_store.dart';
import 'package:fcr_code/ch17/token_store.dart';
import 'package:fcr_code/ch19/cart_summary_page.dart';
import 'package:fcr_code/ch19/localized_app.dart';
import 'package:fcr_code/ch20/checkout_service.dart';
import 'package:fcr_code/ch20/receipt_card.dart';
import 'package:fcr_code/ch21/error_reporting.dart';
import 'package:fcr_code/ch23/data/fake_api.dart';
import 'package:fcr_code/ch23/data/inspection_store.dart';
import 'package:fcr_code/ch23/data/sample_data.dart';
import 'package:fcr_code/ch23/domain/inspection.dart';
import 'package:fcr_code/ch23/sitecheck_app.dart';
import 'package:fcr_code/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const fontsDir = String.fromEnvironment('FONTS_DIR');
const out = '../../../../assets/screenshots';

Future<void> loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('$fontsDir/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Phone-sized window: 360 x 760 logical pixels at 2.5x.
void usePhone(WidgetTester tester, {double height = 760}) {
  tester.view.physicalSize = Size(900, height * 2.5);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

Widget app(Widget home) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(colorSchemeSeed: const Color(0xFF0B6BCB)),
  home: home,
);

void main() {
  setUpAll(() async {
    if (fontsDir.isEmpty) throw StateError('Pass --dart-define=FONTS_DIR=...');
    await loadFont('Roboto', [
      'roboto-regular.ttf',
      'roboto-medium.ttf',
      'roboto-bold.ttf',
    ]);
    await loadFont('MaterialIcons', ['materialicons-regular.otf']);
    // Arabic glyphs for Chapter 19 (SIL Open Font License, book/assets/fonts).
    final arabic = FontLoader('Noto Sans Arabic')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('../../assets/fonts/NotoSansArabic.ttf').readAsBytesSync(),
          ),
        ),
      );
    await arabic.load();
  });

  testWidgets('ch08 registration form with errors', (tester) async {
    usePhone(tester, height: 900);
    await tester.pumpWidget(
      app(RegistrationPage(today: DateTime(2026, 12, 22))),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/ch08-registration.png'),
    );
  });

  testWidgets('ch11 light and dark themes', (tester) async {
    tester.view.physicalSize = const Size(720 * 2.5, 556 * 2.5);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    Widget themed(String name, ThemeData theme) => Expanded(
      child: Theme(
        data: theme,
        child: Scaffold(
          appBar: AppBar(title: Text(name)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: const [ThemePreview()],
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Row(
          children: [
            themed('Light theme', AppTheme.light),
            themed('Dark theme', AppTheme.dark),
          ],
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/ch11-light-dark.png'),
    );
  });

  testWidgets('ch11 adaptive shell on a tablet', (tester) async {
    WidgetsApp.debugAllowBannerOverride = false;
    addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
    tester.view.physicalSize = const Size(860 * 2, 520 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ShopAdminApp(initialMode: ThemeMode.light));
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mei Lin'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/ch11-adaptive-shell.png'),
    );
  });

  testWidgets('ch12 custom painted sales chart', (tester) async {
    usePhone(tester, height: 470);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SalesChartPage(),
      ),
    );
    final chart = find.descendant(
      of: find.byType(SalesChart),
      matching: find.byType(CustomPaint),
    );
    final rect = tester.getRect(chart);
    await tester.tapAt(
      Offset(rect.left + rect.width / 7 * 5.5, rect.bottom - 40),
    );
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/ch12-sales-chart.png'),
    );
  });

  testWidgets('ch13 onboarding, second page', (tester) async {
    usePhone(tester, height: 640);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: OnboardingFlow(onFinished: () {}),
      ),
    );
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/ch13-onboarding.png'),
    );
  });

  testWidgets('ch14 provider shop, cart screen', (tester) async {
    WidgetsApp.debugAllowBannerOverride = false;
    addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
    usePhone(tester, height: 520);
    await tester.pumpWidget(
      ProviderShopApp(
        createCatalog: () => FakeCatalogRepository(delay: Duration.zero),
      ),
    );
    await tester.pumpAndSettle();
    for (final name in [
      'Wireless Earbuds',
      'Wireless Earbuds',
      'Mechanical Keyboard',
      'Desk Plant (Pothos)',
    ]) {
      await tester.tap(find.byTooltip('Add $name to cart'));
    }
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cart (4)'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/ch14-cart.png'),
    );
  });

  testWidgets('ch19 cart in English and Arabic', (tester) async {
    WidgetsApp.debugAllowBannerOverride = false;
    addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
    tester.view.physicalSize = const Size(1860, 1500);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final today = DateTime(2026, 12, 27);
    // The test engine has no system fonts, so Arabic needs a fallback here.
    // On a phone the system supplies one; LocalizedShopApp needs no change.
    const fallback = ['Noto Sans Arabic'];
    final theme = AppTheme.light.copyWith(
      textTheme: AppTheme.light.textTheme.apply(fontFamilyFallback: fallback),
      primaryTextTheme: AppTheme.light.primaryTextTheme.apply(
        fontFamilyFallback: fallback,
      ),
    );
    // The same app as LocalizedShopApp, with the fallback theme.
    Widget phone(Locale locale) => SizedBox(
      width: 360,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: theme,
        home: CartSummaryPage(
          cart: sampleCart(),
          onLocaleChanged: (_) {},
          today: today,
        ),
      ),
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('pair'),
        child: ColoredBox(
          color: Colors.white,
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              phone(const Locale('en')),
              const SizedBox(width: 24),
              phone(const Locale('ar')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('pair')),
      matchesGoldenFile('$out/ch19-cart-en-ar.png'),
    );
  });

  testWidgets('ch20 golden file next to real fonts', (tester) async {
    WidgetsApp.debugAllowBannerOverride = false;
    addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
    tester.view.physicalSize = const Size(1800, 950);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    // The image committed by test/goldens/receipt_card_test.dart.
    final golden = MemoryImage(
      File('test/goldens/receipt_card_light.png').readAsBytesSync(),
    );
    final receipt = Receipt(
      reference: 'TX-1',
      amountCents: 25749,
      itemCount: 4,
      paidAt: DateTime(2026, 12, 23, 14, 30),
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('pair'),
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image(
                    image: golden,
                    width: 320,
                    filterQuality: FilterQuality.none,
                  ),
                  const SizedBox(width: 48),
                  SizedBox(width: 320, child: ReceiptCard(receipt: receipt)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => precacheImage(golden, tester.element(find.byType(Image))),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('pair')),
      matchesGoldenFile('$out/ch20-golden-vs-fonts.png'),
    );
  });

  testWidgets('ch21 error widget in debug and release', (tester) async {
    WidgetsApp.debugAllowBannerOverride = false;
    addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
    tester.view.physicalSize = const Size(1800, 760);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    Widget tile(String name, String price) =>
        ListTile(title: Text(name), trailing: Text(price));
    Widget panel(String title, Widget broken) => Expanded(
      child: Card.outlined(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            tile('Mug', '\$12.00'),
            SizedBox(height: 92, child: broken),
            tile('Notebook', '\$4.50'),
          ],
        ),
      ),
    );
    final product = <String, String?>{'name': 'Tea'};
    // The red box asks for "monospace", which tests do not have.
    final mono = FontLoader('JetBrains Mono')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('../../assets/fonts/JetBrainsMono.ttf').readAsBytesSync(),
          ),
        ),
      );
    await mono.load();
    final savedStyle = RenderErrorBox.textStyle;
    RenderErrorBox.textStyle = ui.TextStyle(
      color: const Color(0xFFFFFF66),
      fontFamily: 'JetBrains Mono',
      fontSize: 12,
      fontWeight: FontWeight.bold,
    );
    addTearDown(() => RenderErrorBox.textStyle = savedStyle);

    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('pair'),
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  panel(
                    'Debug build',
                    Builder(builder: (_) => tile('Tea', product['price']!)),
                  ),
                  const SizedBox(width: 12),
                  panel('Release build', const FriendlyErrorBox()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isA<TypeError>());
    await expectLater(
      find.byKey(const ValueKey('pair')),
      matchesGoldenFile('$out/ch21-error-widget.png'),
    );
  });

  testWidgets('ch23 SiteCheck list and checklist', (tester) async {
    WidgetsApp.debugAllowBannerOverride = false;
    addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
    tester.view.physicalSize = const Size(1860, 2250);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    // Left: offline, one report waiting and one inspection started.
    var done = sampleInspections()[0];
    for (final item in done.items) {
      done = done.answer(item.id, result: ItemResult.pass);
    }
    final started = sampleInspections()[1]
        .answer('exits', result: ItemResult.pass)
        .answer('extinguishers', result: ItemResult.pass);
    final listFile = _MemoryJsonStore();
    await InspectionStore(listFile).write((
      inspections: [
        done.copyWith(status: InspectionStatus.waiting),
        started,
        sampleInspections()[2],
      ],
      outbox: {done.id},
    ));
    final offline = FakeSiteCheckApi()..online = false;

    // Right: the started inspection, after an early Submit.
    final checklistFile = _MemoryJsonStore();
    await InspectionStore(checklistFile)
        .write((inspections: [started], outbox: <String>{}));

    Widget phone(Key key, FakeSiteCheckApi api, JsonFileStore file) => SizedBox(
      key: key,
      width: 360,
      child: SiteCheckApp(
        api: api,
        store: InspectionStore(file),
        tokens: _MemoryTokenStore(),
        signedIn: true,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('pair'),
        child: ColoredBox(
          color: Colors.white,
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              phone(const ValueKey('list'), offline, listFile),
              const SizedBox(width: 24),
              phone(
                const ValueKey('checklist'),
                FakeSiteCheckApi(inspections: [started])..online = false,
                checklistFile,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Finder right(Finder finder) => find.descendant(
      of: find.byKey(const ValueKey('checklist')),
      matching: finder,
    );
    await tester.tap(right(find.text('Northgate Primary School')));
    await tester.pumpAndSettle();
    await tester.tap(
      right(
        find.descendant(
          of: find.byKey(const ValueKey('alarm')),
          matching: find.text('Fail'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(right(find.text('Submit')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('pair')),
      matchesGoldenFile('$out/ch23-sitecheck.png'),
    );
  });
}

class _MemoryJsonStore extends JsonFileStore {
  _MemoryJsonStore() : super('memory.json');
  Map<String, Object?>? saved;

  @override
  Future<Map<String, Object?>?> read() async => saved;
  @override
  Future<void> write(Map<String, Object?> json) async => saved = json;
  @override
  Future<void> delete() async => saved = null;
}

class _MemoryTokenStore extends TokenStore {
  @override
  Future<String?> read() async => 'token';
  @override
  Future<void> save(String token) async {}
  @override
  Future<void> clear() async {}
}
