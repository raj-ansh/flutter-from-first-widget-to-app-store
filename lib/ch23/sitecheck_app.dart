import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../ch17/token_store.dart';
import 'data/auth_controller.dart';
import 'data/inspection_repository.dart';
import 'data/inspection_store.dart';
import 'data/sitecheck_api.dart';
import 'l10n/sitecheck_localizations.dart';
import 'ui/router.dart';
import 'ui/theme.dart';

// #docregion app
/// The SiteCheck app. Everything it depends on comes in through the
/// constructor: main() passes the real services, tests pass fakes.
class SiteCheckApp extends StatefulWidget {
  const SiteCheckApp({
    super.key,
    required this.api,
    required this.store,
    required this.tokens,
    this.signedIn = false,
    this.locale,
  });

  final SiteCheckApi api;
  final InspectionStore store;
  final TokenStore tokens;
  final bool signedIn;
  final Locale? locale; // null: the device's language

  @override
  State<SiteCheckApp> createState() => _SiteCheckAppState();
}

class _SiteCheckAppState extends State<SiteCheckApp> {
  late final _repository = InspectionRepository(widget.api, widget.store);
  late final _auth = AuthController(
    widget.api,
    widget.tokens,
    _repository,
    initiallySignedIn: widget.signedIn,
  );
  late final GoRouter _router = createSiteCheckRouter(_auth);

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: _repository),
      ChangeNotifierProvider.value(value: _auth),
    ],
    child: MaterialApp.router(
      onGenerateTitle: (context) => SiteCheckLocalizations.of(context).appTitle,
      theme: siteCheckTheme(Brightness.light),
      darkTheme: siteCheckTheme(Brightness.dark),
      locale: widget.locale,
      localizationsDelegates: SiteCheckLocalizations.localizationsDelegates,
      supportedLocales: SiteCheckLocalizations.supportedLocales,
      routerConfig: _router,
    ),
  );
}
// #enddocregion app
