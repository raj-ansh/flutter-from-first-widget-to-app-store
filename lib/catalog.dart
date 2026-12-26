import 'package:flutter/widgets.dart';

import 'ch01/hello_flutter.dart' as ch01;
import 'ch02/hot_reload_lab.dart' as ch02;
import 'ch06/buttons_demo.dart' as ch06_buttons;
import 'ch06/counter_page.dart' as ch06_counter;
import 'ch06/greeting_card.dart' as ch06_greeting;
import 'ch06/inherited_config.dart' as ch06_inherited;
import 'ch06/keys_demo.dart' as ch06_keys;
import 'ch06/lifecycle_demo.dart' as ch06_lifecycle;
import 'ch06/product.dart' as ch06_data;
import 'ch06/product_card.dart' as ch06_product;
import 'ch06/text_demo.dart' as ch06_text;
import 'ch07/container_demo.dart' as ch07_container;
import 'ch07/custom_layout_demo.dart' as ch07_custom;
import 'ch07/flex_demo.dart' as ch07_flex;
import 'ch07/product_detail_page.dart' as ch07_detail;
import 'ch07/sizing_demo.dart' as ch07_sizing;
import 'ch07/stack_wrap_demo.dart' as ch07_stack;
import 'ch08/focus_demo.dart' as ch08_focus;
import 'ch08/formatters.dart' as ch08_formatters;
import 'ch08/pickers_demo.dart' as ch08_pickers;
import 'ch08/registration_page.dart' as ch08_registration;
import 'ch08/selection_controls_demo.dart' as ch08_selection;
import 'ch08/text_field_demo.dart' as ch08_text;
import 'ch09/catalog_page.dart' as ch09_catalog;
import 'ch09/cupertino_demo.dart' as ch09_cupertino;
import 'ch09/grid_demo.dart' as ch09_grid;
import 'ch09/list_demo.dart' as ch09_list;
import 'ch09/shop_shell.dart' as ch09_shell;
import 'ch09/table_demo.dart' as ch09_table;
import 'ch09/tabs_demo.dart' as ch09_tabs;
import 'ch10/dialogs_demo.dart' as ch10_dialogs;
import 'ch10/named_routes.dart' as ch10_named;
import 'ch10/navigator_basics.dart' as ch10_nav;
import 'ch10/shop_router/app_router.dart' as ch10_router;
import 'ch11/adaptive_controls.dart' as ch11_controls;
import 'ch11/color_roles.dart' as ch11_roles;
import 'ch11/shop_admin/shop_admin_app.dart' as ch11_admin;
import 'ch12/assets_demo.dart' as ch12_assets;
import 'ch12/gesture_lab.dart' as ch12_gestures;
import 'ch12/sales_chart.dart' as ch12_chart;
import 'ch12/status_board.dart' as ch12_board;
import 'ch12/store_map_viewer.dart' as ch12_map;
import 'ch12/swipe_orders.dart' as ch12_swipe;
import 'ch13/explicit_animations.dart' as ch13_explicit;
import 'ch13/hero_catalog.dart' as ch13_hero;
import 'ch13/implicit_animations.dart' as ch13_implicit;
import 'ch13/onboarding.dart' as ch13_onboarding;
import 'ch13/physics_and_painting.dart' as ch13_motion;
import 'ch14/cart_scope.dart' as ch14_scope;
import 'ch14/lifting_state.dart' as ch14_lifting;
import 'ch14/notifiers_demo.dart' as ch14_notifiers;
import 'ch14/provider_shop.dart' as ch14_provider;
import 'ch14/shop_settings.dart' as ch14_settings;
import 'ch15/bloc/orders_cubit.dart' as ch15_cubit;
import 'ch15/mvvm/orders_view.dart' as ch15_mvvm;
import 'ch15/riverpod/orders_riverpod.dart' as ch15_riverpod;
import 'ch16/network_demos.dart' as ch16;
import 'ch17/offline_orders_demo.dart' as ch17_offline;
import 'ch17/settings_app.dart' as ch17_settings;
import 'ch18/camera_page.dart' as ch18_camera;
import 'ch18/support_page.dart' as ch18;
import 'ch19/localized_app.dart' as ch19;
import 'ch20/checkout_page.dart' as ch20;
import 'ch21/order_history.dart' as ch21;
import 'ch22/build_info_page.dart' as ch22;
import 'ch23/sitecheck_demo.dart' as ch23;

/// One runnable example in the companion app.
class Example {
  const Example({
    required this.chapter,
    required this.title,
    required this.builder,
    this.smokeTest = true,
  });

  /// Chapter number in the book.
  final int chapter;

  /// Title shown in the example browser.
  final String title;

  /// Builds the example screen.
  final WidgetBuilder builder;

  /// Whether the automated smoke test can build this example.
  /// Examples that need a camera, a web view or other device services
  /// set this to false.
  final bool smokeTest;
}

/// Every example in the book, in chapter order.
final List<Example> examples = [
  Example(
    chapter: 1,
    title: 'Hello Flutter',
    builder: (_) => const ch01.HelloPage(),
  ),
  Example(
    chapter: 2,
    title: 'Hot reload lab',
    builder: (_) => const ch02.HotReloadLab(),
  ),
  Example(
    chapter: 6,
    title: 'Greeting cards',
    builder: (_) => const ch06_greeting.GreetingCardDemo(),
  ),
  Example(
    chapter: 6,
    title: 'Counter',
    builder: (_) => const ch06_counter.CounterPage(),
  ),
  Example(
    chapter: 6,
    title: 'State lifecycle',
    builder: (_) => const ch06_lifecycle.LifecycleDemo(),
  ),
  Example(
    chapter: 6,
    title: 'Keys',
    builder: (_) => const ch06_keys.KeysDemo(),
  ),
  Example(
    chapter: 6,
    title: 'InheritedWidget',
    builder: (_) => const ch06_inherited.InheritedConfigDemo(),
  ),
  Example(
    chapter: 6,
    title: 'Text',
    builder: (_) => const ch06_text.TextDemo(),
  ),
  Example(
    chapter: 6,
    title: 'Buttons',
    builder: (_) => const ch06_buttons.ButtonsDemo(),
  ),
  Example(
    chapter: 6,
    title: 'Product cards',
    builder: (_) => const ch06_product.ProductCardDemo(),
  ),
  Example(
    chapter: 7,
    title: 'Sizing and alignment',
    builder: (_) => const ch07_sizing.SizingDemo(),
  ),
  Example(
    chapter: 7,
    title: 'Container',
    builder: (_) => const ch07_container.ContainerDemo(),
  ),
  Example(
    chapter: 7,
    title: 'Row, Column and Flex',
    builder: (_) => const ch07_flex.FlexDemo(),
  ),
  Example(
    chapter: 7,
    title: 'Stack and Wrap',
    builder: (_) => const ch07_stack.StackWrapDemo(),
  ),
  Example(
    chapter: 7,
    title: 'Custom layout',
    builder: (_) => const ch07_custom.CustomLayoutDemo(),
  ),
  Example(
    chapter: 7,
    title: 'Responsive product page',
    builder: (_) =>
        ch07_detail.ProductDetailPage(product: ch06_data.sampleProducts.first),
  ),
  Example(
    chapter: 8,
    title: 'Text fields',
    builder: (_) => const ch08_text.TextFieldDemo(),
  ),
  Example(
    chapter: 8,
    title: 'Focus and the keyboard',
    builder: (_) => const ch08_focus.FocusDemo(),
  ),
  Example(
    chapter: 8,
    title: 'Input formatters',
    builder: (_) => const ch08_formatters.FormattersDemo(),
  ),
  Example(
    chapter: 8,
    title: 'Selection controls',
    builder: (_) => const ch08_selection.SelectionControlsDemo(),
  ),
  Example(
    chapter: 8,
    title: 'Date and time pickers',
    builder: (_) => const ch08_pickers.PickersDemo(),
  ),
  Example(
    chapter: 8,
    title: 'Registration form',
    builder: (_) => const ch08_registration.RegistrationPage(),
  ),
  Example(
    chapter: 9,
    title: 'Long lists',
    builder: (_) => const ch09_list.LongListDemo(),
  ),
  Example(
    chapter: 9,
    title: 'Grids',
    builder: (_) => const ch09_grid.GridDemo(),
  ),
  Example(
    chapter: 9,
    title: 'Tables',
    builder: (_) => const ch09_table.TablesDemo(),
  ),
  Example(
    chapter: 9,
    title: 'Scaffold and navigation bar',
    builder: (_) => const ch09_shell.ShopShell(),
  ),
  Example(
    chapter: 9,
    title: 'Tabs',
    builder: (_) => const ch09_tabs.OrderTabs(),
  ),
  Example(
    chapter: 9,
    title: 'Tabs with a controller',
    builder: (_) => const ch09_tabs.ControlledTabs(),
  ),
  Example(
    chapter: 9,
    title: 'Cupertino tabs',
    builder: (_) => const ch09_cupertino.CupertinoShopDemo(),
  ),
  Example(
    chapter: 9,
    title: 'Product catalog',
    builder: (_) => ch09_catalog.CatalogPage(
      repository: ch09_catalog.FakeCatalogRepository(),
    ),
  ),
  Example(
    chapter: 10,
    title: 'Push, pop and results',
    builder: (_) => const ch10_nav.ProductListPage(),
  ),
  Example(
    chapter: 10,
    title: 'Named routes',
    builder: (_) => const ch10_named.NamedRoutesApp(),
  ),
  Example(
    chapter: 10,
    title: 'Dialogs, sheets and menus',
    builder: (_) => const ch10_dialogs.DialogsDemo(),
  ),
  Example(
    chapter: 10,
    title: 'Shop with go_router',
    builder: (_) => const ch10_router.ShopRouterApp(),
  ),
  Example(
    chapter: 11,
    title: 'Color roles',
    builder: (_) => const ch11_roles.ColorRolesPage(),
  ),
  Example(
    chapter: 11,
    title: 'Adaptive controls',
    builder: (_) => const ch11_controls.AdaptiveControlsDemo(),
  ),
  Example(
    chapter: 11,
    title: 'Themed, adaptive shop admin',
    builder: (_) => const ch11_admin.ShopAdminApp(),
  ),
  Example(
    chapter: 12,
    title: 'Assets and fonts',
    builder: (_) => const ch12_assets.AssetsDemo(),
  ),
  Example(
    chapter: 12,
    title: 'Gestures',
    builder: (_) => const ch12_gestures.GestureLab(),
  ),
  Example(
    chapter: 12,
    title: 'Swipe to archive',
    builder: (_) => const ch12_swipe.SwipeOrdersPage(),
  ),
  Example(
    chapter: 12,
    title: 'Drag and drop board',
    builder: (_) => const ch12_board.StatusBoard(),
  ),
  Example(
    chapter: 12,
    title: 'Pan and zoom',
    builder: (_) => const ch12_map.StoreMapViewer(),
  ),
  Example(
    chapter: 12,
    title: 'Custom painted chart',
    builder: (_) => const ch12_chart.SalesChartPage(),
  ),
  Example(
    chapter: 13,
    title: 'Implicit animations',
    builder: (_) => const ch13_implicit.ImplicitAnimationsDemo(),
  ),
  Example(
    chapter: 13,
    title: 'Explicit animations',
    builder: (_) => const ch13_explicit.ExplicitAnimationsDemo(),
  ),
  Example(
    chapter: 13,
    title: 'Onboarding flow',
    builder: (context) => ch13_onboarding.OnboardingFlow(
      onFinished: () => Navigator.of(context).pop(),
    ),
  ),
  Example(
    chapter: 13,
    title: 'Hero transition',
    builder: (_) => const ch13_hero.HeroCatalog(),
  ),
  Example(
    chapter: 13,
    title: 'Physics and painting',
    builder: (_) => const ch13_motion.MotionDemo(),
  ),
  Example(
    chapter: 14,
    title: 'Lifting state up',
    builder: (_) => const ch14_lifting.LiftingStateDemo(),
  ),
  Example(
    chapter: 14,
    title: 'ValueNotifier and ListenableBuilder',
    builder: (_) => const ch14_notifiers.NotifiersDemo(),
  ),
  Example(
    chapter: 14,
    title: 'InheritedNotifier cart',
    builder: (_) => const ch14_scope.CartScopeDemo(),
  ),
  Example(
    chapter: 14,
    title: 'Provider shop',
    builder: (_) => const ch14_provider.ProviderShopApp(),
  ),
  Example(
    chapter: 14,
    title: 'InheritedModel settings',
    builder: (_) => const ch14_settings.ShopSettingsDemo(),
  ),
  Example(
    chapter: 15,
    title: 'Orders with MVVM',
    builder: (_) => const ch15_mvvm.MvvmOrdersScreen(),
  ),
  Example(
    chapter: 15,
    title: 'Orders with Riverpod',
    builder: (_) => const ch15_riverpod.RiverpodOrdersScreen(),
  ),
  Example(
    chapter: 15,
    title: 'Orders with Cubit',
    builder: (_) => const ch15_cubit.CubitOrdersScreen(),
  ),
  Example(
    chapter: 16,
    title: 'Product search over HTTP',
    builder: (_) => const ch16.SearchDemo(),
    smokeTest: false, // needs: dart run tool/api_server.dart
  ),
  Example(
    chapter: 16,
    title: 'Product detail with FutureBuilder',
    builder: (_) => const ch16.DetailDemo(),
    smokeTest: false, // needs: dart run tool/api_server.dart
  ),
  Example(
    chapter: 16,
    title: 'Chapter 15 orders over HTTP',
    builder: (_) => const ch16.HttpOrdersDemo(),
    smokeTest: false, // needs: dart run tool/api_server.dart
  ),
  Example(
    chapter: 16,
    title: 'Live orders over WebSocket',
    builder: (_) => const ch16.LiveOrdersDemo(),
    smokeTest: false, // needs: dart run tool/api_server.dart
  ),
  Example(
    chapter: 17,
    title: 'Saved settings and first-launch onboarding',
    builder: (_) => const ch17_settings.SettingsDemo(),
    smokeTest: false, // uses the device's preferences plugin
  ),
  Example(
    chapter: 17,
    title: 'Orders with an offline cache',
    builder: (_) => const ch17_offline.OfflineOrdersDemo(),
    smokeTest: false, // needs SQLite and tool/api_server.dart
  ),
  Example(
    chapter: 18,
    title: 'Help and support: channels, Pigeon and plugins',
    builder: (_) => const ch18.SupportDemo(),
    smokeTest: false, // needs the Kotlin or Swift side
  ),
  Example(
    chapter: 18,
    title: 'In-app camera viewfinder',
    builder: (_) => const ch18_camera.CameraCapturePage(),
    smokeTest: false, // needs a camera
  ),
  Example(
    chapter: 19,
    title: 'A cart in English, Spanish and Arabic',
    builder: (_) => const ch19.LocalizedShopDemo(),
  ),
  Example(
    chapter: 20,
    title: 'Checkout with a fake payment provider',
    builder: (_) => const ch20.CheckoutDemo(),
  ),
  Example(
    chapter: 21,
    title: 'Order history: slow and fast list',
    builder: (_) => const ch21.OrderHistoryDemo(),
  ),
  Example(
    chapter: 22,
    title: 'Build information: version and environment',
    builder: (_) => const ch22.BuildInfoPage(),
  ),
  Example(
    chapter: 23,
    title: 'SiteCheck: field inspections, online and offline',
    builder: (_) => const ch23.SiteCheckDemo(),
  ),
];
