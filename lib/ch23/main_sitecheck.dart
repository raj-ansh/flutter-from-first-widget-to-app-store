// SiteCheck against the test server (Chapter 23):
//   dart run tool/sitecheck_server.dart
//   flutter run -t lib/ch23/main_sitecheck.dart \
//     --dart-define-from-file=config/dev.json
// On an Android device, forward the port first: adb reverse tcp:8080
// tcp:8080 (Chapter 16). Sign in with any email and the password
// "inspect".
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../ch16/api_client.dart';
import '../ch17/json_file_store.dart';
import '../ch17/token_store.dart';
import '../ch22/app_config.dart';
import 'data/inspection_store.dart';
import 'data/sitecheck_api.dart';
import 'sitecheck_app.dart';

// #docregion main
/// The composition root: the one place that chooses real
/// implementations and connects them.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment(); // Chapter 22
  final tokens = TokenStore(); // Chapter 17: Keychain or Keystore
  final client = ApiClient(
    AuthClient(http.Client(), tokens), // adds the token to each request
    baseUrl: config.apiUrl,
  );
  runApp(
    SiteCheckApp(
      api: HttpSiteCheckApi(client),
      store: InspectionStore(JsonFileStore('sitecheck.json')),
      tokens: tokens,
      signedIn: await tokens.read() != null, // skip sign-in if possible
    ),
  );
}
// #enddocregion main
