import 'package:fcr_code/ch09/orders.dart';
import 'package:fcr_code/ch13/explicit_animations.dart';
import 'package:fcr_code/ch13/hero_catalog.dart';
import 'package:fcr_code/ch13/implicit_animations.dart';
import 'package:fcr_code/ch13/onboarding.dart';
import 'package:fcr_code/ch13/physics_and_painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget app(Widget child) => MaterialApp(home: Scaffold(body: child));

/// The opacity of the nearest FadeTransition above [text].
double opacityOf(WidgetTester tester, String text) => tester
    .widget<FadeTransition>(
      find
          .ancestor(of: find.text(text), matching: find.byType(FadeTransition))
          .first,
    )
    .opacity
    .value;

/// A widget that forgets to dispose its controller.
class _LeakyTicker extends StatefulWidget {
  const _LeakyTicker();

  @override
  State<_LeakyTicker> createState() => _LeakyTickerState();
}

class _LeakyTickerState extends State<_LeakyTicker>
    with SingleTickerProviderStateMixin {
  /// Kept so that the test can clean up after the deliberate leak.
  static AnimationController? leaked;

  late final _controller = leaked = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _controller, child: const Icon(Icons.sync));
}

/// A widget with two controllers but a single-ticker mixin.
class _TwoControllers extends StatefulWidget {
  const _TwoControllers();

  @override
  State<_TwoControllers> createState() => _TwoControllersState();
}

class _TwoControllersState extends State<_TwoControllers>
    with SingleTickerProviderStateMixin {
  AnimationController? _fade;
  AnimationController? _slide;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this);
    _slide = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _fade?.dispose();
    _slide?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  group('implicit animations', () {
    testWidgets('AnimatedSwitcher shows both icons during the switch', (
      tester,
    ) async {
      var favorite = false;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => FavoriteButton(
              favorite: favorite,
              onChanged: (value) => setState(() => favorite = value),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(IconButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite_border), findsNothing);
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    });

    // #docregion total-test
    testWidgets('the total counts to its new value', (tester) async {
      await tester.pumpWidget(app(const AnimatedTotal(cents: 1000)));
      expect(find.text('\$10.00'), findsOneWidget); // no animation at first

      await tester.pumpWidget(app(const AnimatedTotal(cents: 3000)));
      await tester.pump(const Duration(milliseconds: 250));
      final halfway = tester.widget<Text>(find.byType(Text)).data!;
      expect(halfway, isNot('\$10.00'));
      expect(halfway, isNot('\$30.00'));

      await tester.pumpAndSettle();
      expect(find.text('\$30.00'), findsOneWidget);
    });
    // #enddocregion total-test

    testWidgets('the order card grows to show its details', (tester) async {
      await tester.pumpWidget(
        app(ExpandableOrderCard(order: sampleOrders.first)),
      );
      final closed = tester.getSize(find.byType(Card)).height;

      await tester.tap(find.byType(Card));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final halfway = tester.getSize(find.byType(Card)).height;
      await tester.pumpAndSettle();
      final open = tester.getSize(find.byType(Card)).height;

      expect(halfway, greaterThan(closed));
      expect(open, greaterThan(halfway));
      expect(find.textContaining('Asha Verma'), findsOneWidget);
    });
  });

  group('explicit animations', () {
    testWidgets('a repeating animation never settles until it stops', (
      tester,
    ) async {
      await tester.pumpWidget(app(const SyncIndicator(syncing: true)));
      FlutterError? error;
      try {
        await tester.pumpAndSettle();
      } on FlutterError catch (e) {
        error = e;
      }
      expect(error?.message, 'pumpAndSettle timed out');

      await tester.pumpWidget(app(const SyncIndicator(syncing: false)));
      await tester.pumpAndSettle(); // completes: nothing is animating
    });

    testWidgets('the badge bounces when the count goes up', (tester) async {
      double scale() => tester
          .widget<ScaleTransition>(
            find.ancestor(
              of: find.byType(Badge),
              matching: find.byType(ScaleTransition),
            ),
          )
          .scale
          .value;

      await tester.pumpWidget(app(const CartBadge(count: 0)));
      await tester.pumpWidget(app(const CartBadge(count: 1)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(scale(), greaterThan(1.2));

      await tester.pumpAndSettle();
      expect(scale(), 1.0);

      await tester.pumpWidget(app(const CartBadge(count: 0)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(scale(), 1.0); // no bounce when the count goes down
    });

    testWidgets('a controller that is not disposed is reported', (
      tester,
    ) async {
      await tester.pumpWidget(app(const _LeakyTicker()));
      await tester.pumpWidget(app(const SizedBox()));
      expect(
        '${tester.takeException()}',
        contains('was disposed with an active Ticker.'),
      );
      _LeakyTickerState.leaked!.dispose();
    });

    testWidgets('a single-ticker mixin allows one controller', (tester) async {
      await tester.pumpWidget(app(const _TwoControllers()));
      expect(
        '${tester.takeException()}',
        contains(
          'is a SingleTickerProviderStateMixin but multiple tickers '
          'were created.',
        ),
      );
    });
  });

  group('onboarding', () {
    final first = onboardingPages.first;

    // #docregion stagger-test
    testWidgets('the intro animates its parts one after another', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: OnboardingFlow(onFinished: () {})),
      );
      expect(opacityOf(tester, first.title), 0);

      await tester.pump(StaggeredIntro.duration * 0.5);
      expect(opacityOf(tester, first.title), greaterThan(0.5));
      expect(opacityOf(tester, first.body), 0); // starts halfway

      await tester.pump(StaggeredIntro.duration * 0.5);
      expect(opacityOf(tester, first.title), 1);
      expect(opacityOf(tester, first.body), 1);
    });
    // #enddocregion stagger-test

    testWidgets('Next, Next, Get started finishes the flow', (tester) async {
      var finished = false;
      await tester.pumpWidget(
        MaterialApp(home: OnboardingFlow(onFinished: () => finished = true)),
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text(onboardingPages[1].title), findsOneWidget);
      expect(find.bySemanticsLabel('Page 2 of 3'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Get started'), findsOneWidget);
      expect(finished, isFalse);

      await tester.tap(find.text('Get started'));
      expect(finished, isTrue);
    });

    testWidgets('Skip finishes the flow at once', (tester) async {
      var finished = false;
      await tester.pumpWidget(
        MaterialApp(home: OnboardingFlow(onFinished: () => finished = true)),
      );
      await tester.tap(find.text('Skip'));
      expect(finished, isTrue);
    });

    testWidgets('reduced motion shows the content without animating', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        MaterialApp(home: OnboardingFlow(onFinished: () {})),
      );
      expect(opacityOf(tester, first.title), 1);
      expect(opacityOf(tester, first.body), 1);
    });
  });

  group('page transitions', () {
    testWidgets('the details page fades in, with the hero', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HeroCatalog()));
      await tester.tap(find.text('Smart Watch'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final description = showcaseProducts[1].description;
      expect(opacityOf(tester, description), inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(opacityOf(tester, description), 1);
      expect(find.byType(ProductShowcasePage), findsOneWidget);
    });

    testWidgets('two heroes with the same tag are an error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  const Hero(tag: 'product', child: Icon(Icons.watch)),
                  const Hero(tag: 'product', child: Icon(Icons.light)),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const Scaffold(
                          body: Hero(tag: 'product', child: Icon(Icons.watch)),
                        ),
                      ),
                    ),
                    child: const Text('Open'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      expect(
        '${tester.takeException()}',
        contains(
          'There are multiple heroes that share the same tag within a '
          'subtree.',
        ),
      );
    });
  });

  group('physics and painting', () {
    testWidgets('the card springs back after a drag', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MotionDemo()));
      final card = find.text('Drag me and let go');
      final home = tester.getCenter(card);

      await tester.drag(card, const Offset(150, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.getCenter(card).dx - home.dx, greaterThan(20));

      await tester.pumpAndSettle();
      expect(tester.getCenter(card).dx, moreOrLessEquals(home.dx, epsilon: 1));
    });

    testWidgets('the ring animates from the value it shows now', (
      tester,
    ) async {
      int shown() => int.parse(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byType(ProgressRing),
                matching: find.byType(Text),
              ),
            )
            .data!
            .replaceAll('%', ''),
      );

      await tester.pumpWidget(app(const ProgressRing(progress: 0.25)));
      expect(shown(), 25);

      await tester.pumpWidget(app(const ProgressRing(progress: 1.0)));
      await tester.pump(const Duration(milliseconds: 250));
      final midway = shown();
      expect(midway, inExclusiveRange(25, 100));

      // Interrupted: the new animation starts at the current value.
      await tester.pumpWidget(app(const ProgressRing(progress: 0.0)));
      await tester.pump(const Duration(milliseconds: 1));
      expect(shown(), closeTo(midway, 2));

      await tester.pumpAndSettle();
      expect(shown(), 0);
    });
  });
}
