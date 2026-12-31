import 'package:material_ui/material_ui.dart';

/// The content of one onboarding page.
class OnboardingPage {
  const OnboardingPage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

const onboardingPages = [
  OnboardingPage(
    icon: Icons.storefront_outlined,
    title: 'Run your shop anywhere',
    body: 'Check orders and stock from your phone, tablet or desktop.',
  ),
  OnboardingPage(
    icon: Icons.receipt_long_outlined,
    title: 'Never miss an order',
    body: 'New orders appear at once, and one swipe archives them.',
  ),
  OnboardingPage(
    icon: Icons.insights_outlined,
    title: 'Know your best days',
    body: 'Weekly charts show what sells, and when.',
  ),
];

// #docregion stagger
/// The icon, title and text of a page, animated one after another.
class StaggeredIntro extends StatefulWidget {
  const StaggeredIntro({super.key, required this.page, required this.play});

  final OnboardingPage page;

  /// Starts the animation when it becomes true (the page is visible).
  final bool play;

  static const duration = Duration(milliseconds: 900);

  @override
  State<StaggeredIntro> createState() => _StaggeredIntroState();
}

class _StaggeredIntroState extends State<StaggeredIntro>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: StaggeredIntro.duration,
  );

  // Each element moves during its own part of the 900 milliseconds.
  late final _icon = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.5, curve: Easing.emphasizedDecelerate),
  );
  late final _title = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.25, 0.75, curve: Easing.emphasizedDecelerate),
  );
  late final _body = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.5, 1.0, curve: Easing.standard),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.play && !_started) _start();
  }

  @override
  void didUpdateWidget(StaggeredIntro oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play && !oldWidget.play) _start();
  }

  void _start() {
    _started = true;
    // Respect the system setting that reduces motion.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _icon.dispose();
    _title.dispose();
    _body.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ScaleTransition(
          scale: _icon,
          child: Icon(
            widget.page.icon,
            size: 96,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 32),
        FadeTransition(
          opacity: _title,
          child: SlideTransition(
            position: _title.drive(
              Tween(begin: const Offset(0, 0.4), end: Offset.zero),
            ),
            child: Text(
              widget.page.title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const SizedBox(height: 12),
        FadeTransition(
          opacity: _body,
          child: Text(widget.page.body, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
// #enddocregion stagger

// #docregion dots
/// One dot per page; the current page's dot is wider.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Page ${index + 1} of $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: Durations.medium2,
              curve: Easing.standard,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == index ? scheme.primary : scheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}
// #enddocregion dots

// #docregion flow
/// Three pages that introduce the app, shown on first launch.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _pages = PageController();
  int _index = 0;

  bool get _isLast => _index == onboardingPages.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      widget.onFinished();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(_index + 1);
    } else {
      _pages.nextPage(duration: Durations.medium4, curve: Easing.standard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Visibility(
                visible: !_isLast,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: TextButton(
                  onPressed: widget.onFinished,
                  child: const Text('Skip'),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: onboardingPages.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.all(32),
                  child: StaggeredIntro(
                    page: onboardingPages[index],
                    play: index == _index,
                  ),
                ),
              ),
            ),
            PageDots(count: onboardingPages.length, index: _index),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: AnimatedSwitcher(
                    duration: Durations.short4,
                    child: Text(
                      _isLast ? 'Get started' : 'Next',
                      key: ValueKey(_isLast),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// #enddocregion flow
