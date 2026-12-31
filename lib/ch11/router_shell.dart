import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'adaptive_scaffold.dart';

// #docregion router
/// The shell of the Chapter 10 go_router app, made adaptive. Use it as the
/// builder of `StatefulShellRoute.indexedStack` in place of
/// `ShopShellScaffold`.
class AdaptiveRouterShell extends StatelessWidget {
  const AdaptiveRouterShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      // No title: each page of the router has its own app bar.
      destinations: const [
        ShellDestination(
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront,
          label: 'Shop',
        ),
        ShellDestination(
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long,
          label: 'Orders',
        ),
        ShellDestination(
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          label: 'Account',
        ),
      ],
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      body: navigationShell,
    );
  }
}
// #enddocregion router
