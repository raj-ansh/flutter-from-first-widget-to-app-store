import 'dart:async';

import 'package:fcr_code/ch21/app_log.dart';
import 'package:fcr_code/ch21/debug_flags.dart';
import 'package:fcr_code/ch21/error_reporting.dart';
import 'package:fcr_code/ch21/order_history.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

class RecordingReporter implements CrashReporter {
  final errors = <Object>[];

  @override
  void recordError(Object error, StackTrace? stack, {bool fatal = false}) =>
      errors.add(error);
}

class Exploding extends StatelessWidget {
  const Exploding({super.key});

  @override
  Widget build(BuildContext context) => throw StateError('no product');
}

void main() {
  group('logging', () {
    test('masks card numbers', () {
      expect(maskCard('4242 4242 4242 4242'), '•••• 4242');
      expect(maskCard('12'), '••••');
    });

    // #docregion log-test
    test('INFO is logged, FINE only when the level allows it', () {
      final records = <LogRecord>[];
      setUpLogging(level: Level.INFO, onRecord: records.add);
      addTearDown(Logger.root.clearListeners);

      logPayment(1999, '4242424242424242', ['mug']);

      expect(records.map((r) => r.message), [
        'charging 1999 cents to •••• 4242',
      ]);
      expect(records.single.message, isNot(contains('4242424242424242')));
    });
    // #enddocregion log-test

    test('ALL keeps the FINE record, built lazily', () {
      final records = <LogRecord>[];
      setUpLogging(level: Level.ALL, onRecord: records.add);
      addTearDown(Logger.root.clearListeners);

      logPayment(500, '4000000000000002', ['mug', 'tea']);

      expect(records.last.level, Level.FINE);
      expect(records.last.message, 'items: mug, tea');
    });
  });

  test('debug flags can be turned on and off', () {
    turnOnDebugFlags();
    expect(debugRepaintRainbowEnabled, isTrue);
    expect(timeDilation, 5);
    turnOffDebugFlags();
    expect(debugPaintSizeEnabled, isFalse);
    expect(timeDilation, 1);
  });

  group('error handlers', () {
    // #docregion restore
    // flutter test checks that a test puts these back before it ends, so
    // each test restores them before its first expect.
    late FlutterExceptionHandler? savedOnError;
    late ErrorWidgetBuilder savedBuilder;
    late bool Function(Object, StackTrace)? savedDispatcher;

    setUp(() {
      savedOnError = FlutterError.onError;
      savedBuilder = ErrorWidget.builder;
      savedDispatcher = PlatformDispatcher.instance.onError;
    });

    void restore() {
      FlutterError.onError = savedOnError;
      ErrorWidget.builder = savedBuilder;
      PlatformDispatcher.instance.onError = savedDispatcher;
    }
    // #enddocregion restore

    // #docregion tap-test
    testWidgets('an error in a tap handler reaches the reporter', (
      tester,
    ) async {
      final reporter = RecordingReporter();
      installErrorHandlers(reporter);

      await tester.pumpWidget(
        MaterialApp(
          home: TextButton(
            onPressed: () => throw const FormatException('bad coupon'),
            child: const Text('Apply'),
          ),
        ),
      );
      await tester.tap(find.text('Apply'));
      restore();

      expect(reporter.errors.single, isFormatException);
      // The test framework also saw it; take it so the test passes.
      expect(tester.takeException(), isFormatException);
    });
    // #enddocregion tap-test

    testWidgets('a build error shows the friendly widget', (tester) async {
      final reporter = RecordingReporter();
      installErrorHandlers(reporter, friendlyErrorWidget: true);

      await tester.pumpWidget(const Exploding());
      restore();

      expect(tester.takeException(), isStateError);
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(reporter.errors.single, isStateError);
    });

    testWidgets('debug builds keep the red error box', (tester) async {
      installErrorHandlers(RecordingReporter());

      await tester.pumpWidget(const Exploding());
      restore();

      expect(tester.takeException(), isStateError);
      expect(find.byType(ErrorWidget), findsOneWidget);
    });

    test('uncaught async errors go through PlatformDispatcher', () {
      final reporter = RecordingReporter();
      installErrorHandlers(reporter);

      final handled = PlatformDispatcher.instance.onError!(
        TimeoutException('server'),
        StackTrace.current,
      );
      restore();

      expect(handled, isTrue);
      expect(reporter.errors.single, isA<TimeoutException>());
    });
  });

  group('order history', () {
    final orders = generateOrders(2000);

    test('generates the same orders on every run', () {
      expect(generateOrders(3).map((o) => o.id), [10000, 10001, 10002]);
      expect(orders.last.customer, generateOrders(2000).last.customer);
    });

    // #docregion rows-test
    Future<int> rowsBuilt(WidgetTester tester, Widget history) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: history)));
      return find.byType(OrderRow, skipOffstage: false).evaluate().length;
    }

    testWidgets('the slow list builds every row', (tester) async {
      expect(await rowsBuilt(tester, SlowOrderHistory(orders: orders)), 2000);
    });

    testWidgets('the fast list builds only visible rows', (tester) async {
      final built = await rowsBuilt(tester, FastOrderHistory(orders: orders));
      expect(built, lessThan(20));
    });
    // #enddocregion rows-test

    testWidgets('both lists show the newest order first and filter', (
      tester,
    ) async {
      for (final history in [
        SlowOrderHistory(orders: orders),
        FastOrderHistory(orders: orders),
      ]) {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: history)));
        final first = tester.widget<OrderRow>(find.byType(OrderRow).first);
        expect(first.order.id, 11999);

        await tester.enterText(find.byType(TextField), '10042');
        await tester.pump();
        expect(find.byType(OrderRow), findsOneWidget);
        expect(find.textContaining('#10042'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    // #docregion thumbnail-test
    testWidgets('the thumbnail is decoded at display size', (tester) async {
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const StoreThumbnail(width: 120));

      final image = tester.widget<Image>(find.byType(Image)).image;
      expect(image, isA<ResizeImage>().having((r) => r.width, 'width', 360));
    });
    // #enddocregion thumbnail-test

    testWidgets('the demo switches between the slow and fast list', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: OrderHistoryDemo()));
      expect(find.byType(FastOrderHistory), findsOneWidget);
      await tester.tap(find.text('Slow'));
      await tester.pump();
      expect(find.byType(SlowOrderHistory), findsOneWidget);
    });
  });
}
