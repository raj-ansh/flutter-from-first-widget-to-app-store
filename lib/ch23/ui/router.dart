import 'package:go_router/go_router.dart';

import '../data/auth_controller.dart';
import 'checklist_screen.dart';
import 'inspections_screen.dart';
import 'sign_in_screen.dart';

// #docregion router
/// Every screen except sign-in needs a signed-in inspector. The redirect
/// runs again whenever [auth] changes, so signing in, signing out and
/// an expired session all move to the right screen by themselves.
GoRouter createSiteCheckRouter(AuthController auth) => GoRouter(
  initialLocation: '/inspections',
  refreshListenable: auth,
  redirect: (context, state) {
    final onSignIn = state.matchedLocation == '/sign-in';
    if (!auth.signedIn) return onSignIn ? null : '/sign-in';
    if (onSignIn) return '/inspections';
    return null; // stay
  },
  routes: [
    GoRoute(
      path: '/sign-in',
      builder: (context, state) => const SignInScreen(),
    ),
    GoRoute(
      path: '/inspections',
      builder: (context, state) => const InspectionsScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              ChecklistScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);
// #enddocregion router
