import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'auth.dart';
import 'shop_pages.dart';

// #docregion router
/// Creates the shop's router. Taking [auth] as a parameter, instead of
/// using a global, lets each test start with its own sign-in state.
GoRouter createShopRouter(AuthState auth, {String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: auth, // re-run redirect when sign-in state changes
    redirect: (context, state) =>
        shopRedirect(signedIn: auth.signedIn, location: state.uri),
    errorBuilder: (context, state) =>
        NotFoundScreen(location: state.uri.toString()),
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/catalog'),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(auth: auth),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShopShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalog',
                builder: (context, state) => CatalogScreen(
                  category: state.uri.queryParameters['category'],
                ),
                routes: [
                  GoRoute(
                    path: 'product/:id', // relative: /catalog/product/:id
                    builder: (context, state) =>
                        ProductScreen(id: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const OrdersScreen(),
                routes: [
                  GoRoute(
                    path: ':orderId',
                    redirect: (context, state) =>
                        int.tryParse(state.pathParameters['orderId']!) == null
                        ? '/orders' // not a number: back to the list
                        : null,
                    builder: (context, state) => OrderScreen(
                      id: int.parse(state.pathParameters['orderId']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                builder: (context, state) => AccountScreen(auth: auth),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
// #enddocregion router

// #docregion redirect
/// The sign-in guard, as a pure function so it is easy to test.
/// Returns the location to go to instead, or null to allow navigation.
String? shopRedirect({required bool signedIn, required Uri location}) {
  final atLogin = location.path == '/login';
  if (!signedIn && !atLogin) {
    // Remember where the user wanted to go.
    return Uri(
      path: '/login',
      queryParameters: {'from': location.toString()},
    ).toString();
  }
  if (signedIn && atLogin) {
    return location.queryParameters['from'] ?? '/catalog';
  }
  return null;
}
// #enddocregion redirect

// #docregion app
/// The app: [MaterialApp.router] hands navigation to the router.
class ShopRouterApp extends StatefulWidget {
  const ShopRouterApp({super.key});

  @override
  State<ShopRouterApp> createState() => _ShopRouterAppState();
}

class _ShopRouterAppState extends State<ShopRouterApp> {
  final _auth = AuthState();
  late final _router = createShopRouter(_auth); // created once, not per build

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Shop',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0B6BCB)),
      routerConfig: _router,
    );
  }
}

// #enddocregion app
