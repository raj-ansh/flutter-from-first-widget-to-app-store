import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fcr_code/ch15/data/result.dart';
import 'package:fcr_code/ch16/api_client.dart';
import 'package:fcr_code/ch16/api_exception.dart';
import 'package:fcr_code/ch17/json_file_store.dart';
import 'package:fcr_code/ch17/token_store.dart';
import 'package:fcr_code/ch23/data/fake_api.dart';
import 'package:fcr_code/ch23/data/inspection_repository.dart';
import 'package:fcr_code/ch23/data/inspection_store.dart';
import 'package:fcr_code/ch23/data/sample_data.dart';
import 'package:fcr_code/ch23/data/sitecheck_api.dart';
import 'package:fcr_code/ch23/domain/inspection.dart';
import 'package:fcr_code/ch23/sitecheck_app.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

/// A JsonFileStore in memory: widget tests run in fake time, where real
/// file operations never finish.
class MemoryJsonStore extends JsonFileStore {
  MemoryJsonStore() : super('memory.json');

  Map<String, Object?>? saved;
  int writes = 0;

  /// How long each write takes, in order, like a busy disk. Empty: no
  /// delay.
  final writeDelays = <Duration>[];

  @override
  Future<Map<String, Object?>?> read() async => saved;

  @override
  Future<void> write(Map<String, Object?> json) async {
    if (writeDelays.isNotEmpty) {
      await Future<void>.delayed(writeDelays.removeAt(0));
    }
    writes++;
    saved = jsonDecode(jsonEncode(json)) as Map<String, Object?>;
  }

  @override
  Future<void> delete() async => saved = null;
}

void main() {
  group('Inspection', () {
    // #docregion domain-test
    test('the first answer starts the inspection', () {
      final inspection = sampleInspections().first;
      final answered = inspection.answer('exits', result: ItemResult.pass);

      expect(inspection.status, InspectionStatus.assigned); // unchanged
      expect(answered.status, InspectionStatus.inProgress);
      expect(answered.answeredCount, 1);
    });

    test('lists what stops a submission', () {
      final inspection = sampleInspections().first
          .answer('exits', result: ItemResult.pass)
          .answer('wiring', result: ItemResult.fail);

      expect(inspection.problems(), [
        const Unanswered(4),
        MissingNote(inspection.items.last),
      ]);
      final fixed = inspection.answer('wiring', note: 'Loose socket, bay 3');
      expect(fixed.problems(), [const Unanswered(4)]);
    });
    // #enddocregion domain-test

    test('survives a JSON round trip', () {
      final inspection = sampleInspections().first
          .answer('wiring', result: ItemResult.fail, note: 'Loose socket')
          .copyWith(status: InspectionStatus.waiting);
      final json = jsonDecode(jsonEncode(inspection.toJson()));

      expect(Inspection.fromJson(json as Map<String, Object?>), inspection);
    });
  });

  group('HttpSiteCheckApi', () {
    SiteCheckApi apiFor(MockClientHandler handler) => HttpSiteCheckApi(
      ApiClient(
        MockClient(handler),
        baseUrl: Uri.parse('https://api.example.com'),
        retryDelay: Duration.zero,
      ),
    );

    test('reads the token', () async {
      final api = apiFor((request) async {
        expect(request.url.path, '/session');
        return http.Response('{"token": "abc"}', 200);
      });

      expect(await api.signIn('ana@example.com', 'inspect'), 'abc');
    });

    test('a wrong password is a 401', () async {
      final api = apiFor((_) async => http.Response('', 401));

      expect(
        api.signIn('ana@example.com', 'guess'),
        throwsA(isA<HttpStatusException>()),
      );
    });

    test('a reply in the wrong shape is a BadResponseException', () async {
      final api = apiFor((_) async => http.Response('[{"id": 7}]', 200));

      expect(api.fetchInspections(), throwsA(isA<BadResponseException>()));
    });

    test('a report is a PATCH with the answers', () async {
      late http.Request sent;
      final api = apiFor((request) async {
        sent = request;
        return http.Response('', 204);
      });
      final inspection = sampleInspections().first.answer(
        'exits',
        result: ItemResult.pass,
      );

      await api.submit(inspection);

      expect(sent.method, 'PATCH');
      expect(sent.url.path, '/inspections/INS-1042');
      final body = jsonDecode(sent.body) as Map<String, Object?>;
      expect(body['status'], 'submitted');
      expect((body['items'] as List).first, {
        'id': 'exits',
        'question': 'Fire exits are clear and signed',
        'result': 'pass',
      });
    });
  });

  group('InspectionRepository', () {
    late FakeSiteCheckApi api;
    late MemoryJsonStore file;
    late InspectionRepository repository;

    setUp(() {
      api = FakeSiteCheckApi();
      file = MemoryJsonStore();
      repository = InspectionRepository(api, InspectionStore(file));
    });

    // #docregion offline-test
    test('offline, it shows the copy saved on the device', () async {
      await repository.load(); // online: saves the list on the device
      api.online = false;
      // A new repository, as after the app restarts without a network.
      final restarted = InspectionRepository(api, InspectionStore(file));

      final result = await restarted.load();

      final snapshot = (result as Ok<Snapshot>).value;
      expect(snapshot.offline, isTrue);
      expect(snapshot.inspections, hasLength(3));
    });

    test('a report made offline is sent when the server is back', () async {
      await repository.load();
      var inspection = repository.find('INS-1042')!;
      for (final item in inspection.items) {
        inspection = inspection.answer(item.id, result: ItemResult.pass);
      }
      api.online = false;

      final stored = await repository.submit(inspection);

      expect(stored.status, InspectionStatus.waiting);
      expect(repository.waitingCount, 1);
      expect(api.received, isEmpty);

      api.online = true;
      expect(await repository.sync(), 0); // nothing left waiting
      expect(repository.find('INS-1042')!.status, InspectionStatus.submitted);
      expect(api.received.single.id, 'INS-1042');
    });
    // #enddocregion offline-test

    test('without a saved copy, offline is an error', () async {
      api.online = false;

      final result = await repository.load();

      expect(result, isA<Err<Snapshot>>());
      expect((result as Err).error, isA<NetworkException>());
    });

    test('answers on the device win over the server copy', () async {
      await repository.load();
      await repository.save(
        repository.find('INS-1043')!.answer('alarm', result: ItemResult.fail),
      );

      await repository.load(); // the server still says "assigned"

      final mine = repository.find('INS-1043')!;
      expect(mine.status, InspectionStatus.inProgress);
      expect(mine.items[2].result, ItemResult.fail);
    });

    test('two syncs at the same time send a report once', () async {
      await repository.load();
      var inspection = repository.find('INS-1044')!;
      for (final item in inspection.items) {
        inspection = inspection.answer(
          item.id,
          result: ItemResult.notApplicable,
        );
      }
      api.online = false;
      await repository.submit(inspection);
      api.online = true;

      await Future.wait([repository.sync(), repository.sync()]);

      expect(api.received, hasLength(1));
    });

    // #docregion queue-test
    test('saves in quick succession keep the last answer', () async {
      await repository.load();
      final inspection = repository.find('INS-1042')!;
      final writesBefore = file.writes;
      // The first writes are the slowest: started together, they would
      // finish last and leave an old note on the device.
      file.writeDelays.addAll([
        for (var ms = 50; ms >= 0; ms -= 10) Duration(milliseconds: ms),
      ]);

      // Not awaited: like a fast typist changing a note.
      for (final note in ['L', 'Lo', 'Loo', 'Loose']) {
        unawaited(
          repository.save(
            inspection.answer('wiring', result: ItemResult.fail, note: note),
          ),
        );
      }
      await repository.save(
        inspection.answer('wiring', result: ItemResult.fail, note: 'Loose!'),
      );

      await Future<void>.delayed(const Duration(milliseconds: 100));

      final saved = await InspectionStore(file).read();
      expect(saved.inspections.first.items.last.note, 'Loose!');
      expect(file.writes - writesBefore, 5);
    });
    // #enddocregion queue-test

    test('a JsonFileStore on disk round-trips the device copy', () async {
      final dir = await Directory.systemTemp.createTemp('sitecheck');
      addTearDown(() => dir.delete(recursive: true));
      final store = InspectionStore(
        JsonFileStore('sitecheck.json', directory: () async => dir),
      );
      final data = (inspections: sampleInspections(), outbox: {'INS-1043'});

      await store.write(data);
      final read = await store.read();

      expect(read.inspections, data.inspections);
      expect(read.outbox, data.outbox);
    });
  });

  group('SiteCheckApp', () {
    late FakeSiteCheckApi api;
    late MemoryJsonStore file;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      api = FakeSiteCheckApi();
      file = MemoryJsonStore();
    });

    Widget app({bool signedIn = false, Locale locale = const Locale('en')}) =>
        SiteCheckApp(
          api: api,
          store: InspectionStore(file),
          tokens: TokenStore(),
          signedIn: signedIn,
          locale: locale,
        );

    Future<void> signIn(WidgetTester tester, String password) async {
      await tester.enterText(find.byType(TextFormField).at(0), 'a@b.co');
      await tester.enterText(find.byType(TextFormField).at(1), password);
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
    }

    // #docregion answer
    /// Scrolls to a checklist item, which the list builds only when it
    /// comes into view, and taps one of its answers.
    Future<void> answer(WidgetTester tester, String id, String label) async {
      final button = find.descendant(
        of: find.byKey(ValueKey(id)),
        matching: find.text(label),
      );
      await tester.scrollUntilVisible(
        button,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(button);
      await tester.pump();
    }
    // #enddocregion answer

    // #docregion guard-test
    testWidgets('signed out, every route leads to sign-in', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Sign in to SiteCheck'), findsOneWidget);

      await signIn(tester, 'guess');
      expect(find.text('The email or password is wrong.'), findsOneWidget);

      await signIn(tester, FakeSiteCheckApi.password);
      expect(find.text('Inspections'), findsOneWidget);
      expect(find.text('Riverside Warehouse'), findsOneWidget);
    });
    // #enddocregion guard-test

    // #docregion journey-test
    testWidgets('an inspection submitted offline is sent later', (
      tester,
    ) async {
      await tester.pumpWidget(app(signedIn: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Riverside Warehouse'));
      await tester.pumpAndSettle();

      // Submit too early: the screen says what is missing.
      await tester.tap(find.text('Submit'));
      await tester.pump();
      expect(find.text('6 questions have no answer'), findsOneWidget);

      // Fail the last item, which then needs a note; pass the rest.
      for (final id in ['exits', 'extinguishers', 'alarm', 'lighting']) {
        await answer(tester, id, 'Pass');
      }
      await answer(tester, 'first-aid', 'N/A');
      await answer(tester, 'wiring', 'Fail');
      await tester.enterText(find.byType(TextField), 'Loose socket, bay 3');

      api.online = false;
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(
        find.text('Saved. It will be sent when you are online.'),
        findsOneWidget,
      );
      expect(find.text('1 report waiting to be sent'), findsOneWidget);
      expect(find.text('Waiting to send'), findsOneWidget);

      api.online = true;
      await tester.tap(find.text('Send now'));
      await tester.pumpAndSettle();
      expect(find.text('1 report waiting to be sent'), findsNothing);
      expect(find.text('Submitted'), findsOneWidget);
      expect(api.received.single.items.last.note, 'Loose socket, bay 3');
    });
    // #enddocregion journey-test

    testWidgets('signing out warns about unsent reports', (tester) async {
      final store = InspectionStore(file);
      var done = sampleInspections().first;
      for (final item in done.items) {
        done = done.answer(item.id, result: ItemResult.pass);
      }
      await store.write((
        inspections: [done.copyWith(status: InspectionStatus.waiting)],
        outbox: {done.id},
      ));
      api.online = false;
      await tester.pumpWidget(app(signedIn: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Sign out'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          '1 report has not been sent and will be deleted from this device.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Inspections'), findsOneWidget);
    });

    testWidgets('an expired session asks to sign in, keeping the work', (
      tester,
    ) async {
      final store = InspectionStore(file);
      await store.write((
        inspections: [
          sampleInspections().first.answer('exits', result: ItemResult.pass),
        ],
        outbox: <String>{},
      ));
      api.sessionValid = false;
      await tester.pumpWidget(app(signedIn: true));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to SiteCheck'), findsOneWidget);
      expect(file.saved, isNotNull); // the answers are still there
    });

    testWidgets('Arabic runs right to left', (tester) async {
      await tester.pumpWidget(app(signedIn: true, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      expect(find.text('عمليات التفتيش'), findsOneWidget);
      final context = tester.element(find.text('Riverside Warehouse'));
      expect(Directionality.of(context), TextDirection.rtl);
    });
  });

  test('every SiteCheck language has every message', () {
    Set<String> messages(String code) {
      final arb = File('lib/ch23/l10n/sitecheck_$code.arb');
      final json = jsonDecode(arb.readAsStringSync()) as Map<String, Object?>;
      return json.keys.where((key) => !key.startsWith('@')).toSet();
    }

    final template = messages('en');
    for (final code in ['es', 'ar']) {
      expect(messages(code), template, reason: 'sitecheck_$code.arb');
    }
  });
}
