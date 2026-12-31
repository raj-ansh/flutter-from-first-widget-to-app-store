// SiteCheck end to end: the real app, real HTTP to the test server, real
// files. The server runs inside the test, on the same device:
//   flutter test integration_test/sitecheck_test.dart -d <device>
import 'dart:io';

import 'package:fcr_code/ch16/api_client.dart';
import 'package:fcr_code/ch17/json_file_store.dart';
import 'package:fcr_code/ch17/token_store.dart';
import 'package:fcr_code/ch23/data/inspection_store.dart';
import 'package:fcr_code/ch23/data/sitecheck_api.dart';
import 'package:fcr_code/ch23/domain/inspection.dart';
import 'package:fcr_code/ch23/sitecheck_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../tool/sitecheck_server.dart';

/// The token in memory: the test also runs on the desktop test device,
/// which has no Keychain or Keystore plugin.
class MemoryTokenStore extends TokenStore {
  String? token;

  @override
  Future<String?> read() async => token;
  @override
  Future<void> save(String token) async => this.token = token;
  @override
  Future<void> clear() async => token = null;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // #docregion pump-until
  /// Real network calls do not schedule frames, so pumpAndSettle can
  /// return before the answer arrives. Pump until [finder] finds a widget.
  Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
    final deadline = DateTime.now().add(const Duration(seconds: 15));
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) {
        throw TestFailure('Timed out waiting for $finder');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
  // #enddocregion pump-until

  testWidgets('sign in, inspect a site and send the report', (tester) async {
    final server = await SiteCheckServer.start(port: 0);
    final dir = await Directory.systemTemp.createTemp('sitecheck');
    final client = http.Client();
    final tokens = MemoryTokenStore();
    addTearDown(() async {
      client.close();
      await server.close();
      await dir.delete(recursive: true);
    });

    await tester.pumpWidget(
      SiteCheckApp(
        api: HttpSiteCheckApi(
          ApiClient(
            AuthClient(client, tokens),
            baseUrl: Uri.parse('http://127.0.0.1:${server.port}'),
          ),
        ),
        store: InspectionStore(
          JsonFileStore('sitecheck.json', directory: () async => dir),
        ),
        tokens: tokens,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'ana@ex.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'inspect');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await pumpUntilFound(tester, find.text('Harbor View Offices'));

    await tester.tap(find.text('Harbor View Offices'));
    await tester.pumpAndSettle();
    for (final item in server.inspections['INS-1044']!.items) {
      final pass = find.descendant(
        of: find.byKey(ValueKey(item.id)),
        matching: find.text('Pass'),
      );
      await tester.scrollUntilVisible(
        pass,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(pass);
      await tester.pump();
    }
    await tester.tap(find.text('Submit'));
    await pumpUntilFound(tester, find.text('Report sent.'));

    final stored = server.inspections['INS-1044']!;
    expect(stored.status, InspectionStatus.submitted);
    expect(stored.items.every((i) => i.result == ItemResult.pass), isTrue);
    expect(find.text('Submitted'), findsOneWidget);
  });
}
