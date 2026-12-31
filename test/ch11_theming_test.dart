import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fcr_code/ch09/orders.dart';
import 'package:fcr_code/ch11/adaptive_controls.dart';
import 'package:fcr_code/ch11/app_theme.dart';
import 'package:fcr_code/ch11/local_theme.dart';
import 'package:fcr_code/ch11/router_shell.dart';
import 'package:fcr_code/ch11/shop_admin/orders_pane.dart';
import 'package:fcr_code/ch11/shop_admin/shop_admin_app.dart';
import 'package:fcr_code/ch11/status_colors.dart';
import 'package:fcr_code/ch11/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG contrast ratio of two opaque colors.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void useWindow(WidgetTester tester, double width, {double height = 800}) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('AppTheme', () {
    test('has a light and a dark Material 3 theme from one seed', () {
      expect(AppTheme.light.useMaterial3, isTrue);
      expect(AppTheme.light.brightness, Brightness.light);
      expect(AppTheme.dark.brightness, Brightness.dark);
      expect(
        AppTheme.light.colorScheme.primary,
        ColorScheme.fromSeed(seedColor: AppTheme.seed).primary,
      );
    });

    test('every theme registers the status colors', () {
      expect(AppTheme.light.extension<StatusColors>(), isNotNull);
      expect(AppTheme.dark.extension<StatusColors>(), isNotNull);
    });

    test('status colors have readable text in both themes', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        final colors = theme.extension<StatusColors>()!;
        for (final status in OrderStatus.values) {
          final style = colors.forStatus(status);
          expect(
            contrast(style.background, style.foreground),
            greaterThanOrEqualTo(4.5),
            reason: '${theme.brightness} ${status.name}',
          );
        }
      }
    });

    test('lerp goes from one set of status colors to the other', () {
      final light = AppTheme.light.extension<StatusColors>()!;
      final dark = AppTheme.dark.extension<StatusColors>()!;
      expect(light.lerp(dark, 0).open.background, light.open.background);
      expect(light.lerp(dark, 1).open.background, dark.open.background);
      expect(light.lerp(null, 0.5), same(light));
    });

    test('legacy primaryColor does not change the color scheme', () {
      final theme = ThemeData(primaryColor: Colors.red);
      expect(theme.primaryColor, Colors.red);
      expect(theme.colorScheme.primary, isNot(Colors.red));
    });
  });

  testWidgets('a partial text theme is merged with the defaults', (
    tester,
  ) async {
    // ThemeData holds no font sizes yet: Theme.of() adds them for the
    // script of the current locale.
    expect(AppTheme.light.textTheme.titleLarge!.fontSize, isNull);
    late TextStyle titleLarge;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) {
            titleLarge = Theme.of(context).textTheme.titleLarge!;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(titleLarge.fontWeight, FontWeight.w600);
    expect(titleLarge.fontSize, 22);
  });

  testWidgets('a local theme gives the danger zone error colors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: DangerZoneCard(onDelete: () {})),
      ),
    );
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(FilledButton),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color, AppTheme.light.colorScheme.error);
  });

  testWidgets('a theme without the extension makes StatusChip fail', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(),
        home: const Scaffold(body: StatusChip(status: OrderStatus.open)),
      ),
    );
    final error = tester.takeException();
    expect(error, isA<TypeError>());
    expect('$error', contains('Null check operator used on a null value'));
  });

  group('theme mode', () {
    testWidgets('the user can switch to the dark theme', (tester) async {
      await tester.pumpWidget(const ShopAdminApp(initialMode: ThemeMode.light));
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      final element = tester.element(find.text('Order statuses'));
      expect(Theme.of(element).brightness, Brightness.light);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(Theme.of(element).brightness, Brightness.dark);
      final chip = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(StatusChip),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (chip.decoration as ShapeDecoration).color,
        StatusColors.forBrightness(Brightness.dark).open.background,
      );
    });

    testWidgets('ThemeMode.system follows the platform', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(const ShopAdminApp());
      final element = tester.element(find.text('Dashboard').first);
      expect(Theme.of(element).brightness, Brightness.dark);
    });
  });

  group('adaptive controls', () {
    Widget app(TargetPlatform platform) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: const AdaptiveControlsDemo(),
    );

    testWidgets('use Material widgets on Android', (tester) async {
      await tester.pumpWidget(app(TargetPlatform.android));
      expect(find.byType(CupertinoActivityIndicator), findsNothing);

      await tester.tap(find.text('Delete draft'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      expect(find.widgetWithText(TextButton, 'Delete'), findsOneWidget);
    });

    testWidgets('use Cupertino widgets on iOS', (tester) async {
      await tester.pumpWidget(app(TargetPlatform.iOS));
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
      // Switch.adaptive paints the iOS look itself: it does not build a
      // CupertinoSwitch.
      expect(find.byType(Switch), findsOneWidget);
      expect(find.byType(CupertinoSwitch), findsNothing);

      await tester.tap(find.text('Delete draft'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      expect(find.byType(CupertinoDialogAction), findsNWidgets(2));

      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Draft deleted'), findsOneWidget);
    });
  });

  test('window size classes start at 600, 840, 1200 and 1600', () {
    final cases = {
      0.0: WindowSizeClass.compact,
      599.9: WindowSizeClass.compact,
      600.0: WindowSizeClass.medium,
      839.0: WindowSizeClass.medium,
      840.0: WindowSizeClass.expanded,
      1199.0: WindowSizeClass.expanded,
      1200.0: WindowSizeClass.large,
      1600.0: WindowSizeClass.extraLarge,
    };
    cases.forEach((width, expected) {
      expect(WindowSizeClass.fromWidth(width), expected, reason: '$width');
    });
    expect(WindowSizeClass.large >= WindowSizeClass.medium, isTrue);
    expect(WindowSizeClass.compact >= WindowSizeClass.medium, isFalse);
  });

  group('adaptive shop admin', () {
    testWidgets('compact: navigation bar and extended FAB', (tester) async {
      useWindow(tester, 360);
      await tester.pumpWidget(const ShopAdminApp());
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New order'));
      await tester.pumpAndSettle();
      expect(find.text('Walk-in customer'), findsOneWidget);
    });

    // #docregion window-test
    testWidgets('medium: rail with labels', (tester) async {
      useWindow(tester, 700);
      await tester.pumpWidget(const ShopAdminApp());
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isFalse);
      expect(rail.labelType, NavigationRailLabelType.all);
      expect(find.byType(NavigationBar), findsNothing);
    });
    // #enddocregion window-test

    testWidgets('large: extended rail', (tester) async {
      useWindow(tester, 1280);
      await tester.pumpWidget(const ShopAdminApp());
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
    });

    testWidgets('narrow body: details open on their own page', (tester) async {
      useWindow(tester, 700);
      await tester.pumpWidget(const ShopAdminApp());
      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mei Lin'));
      await tester.pumpAndSettle();
      expect(find.byType(OrderDetailsPage), findsOneWidget);
      expect(find.text('Order #1044'), findsOneWidget);
    });

    testWidgets('wide body: details beside the list', (tester) async {
      useWindow(tester, 900);
      await tester.pumpWidget(const ShopAdminApp());
      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(find.text('Select an order'), findsOneWidget);

      await tester.tap(find.text('Mei Lin'));
      await tester.pumpAndSettle();
      expect(find.byType(OrderDetailsPage), findsNothing);
      expect(find.text('Order #1044'), findsOneWidget);
      final row = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Mei Lin'),
          matching: find.byType(ListTile),
        ),
      );
      expect(row.selected, isTrue);
    });
  });

  testWidgets('the go_router shell adapts too', (tester) async {
    useWindow(tester, 1024);
    final router = GoRouter(
      initialLocation: '/shop',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              AdaptiveRouterShell(navigationShell: shell),
          branches: [
            for (final path in ['/shop', '/orders', '/account'])
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: path,
                    builder: (_, _) =>
                        Scaffold(appBar: AppBar(title: Text('Page $path'))),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Page /shop'), findsOneWidget);

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.text('Page /orders'), findsOneWidget);
  });
}
