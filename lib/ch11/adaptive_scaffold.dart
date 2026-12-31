import 'package:material_ui/material_ui.dart';

import 'window_size.dart';

/// One top-level destination of the app.
class ShellDestination {
  const ShellDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// The main action of the current page, shown as a floating action button.
class ShellAction {
  const ShellAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

// #docregion scaffold
/// A scaffold whose navigation fits the window: a bottom navigation bar on
/// compact windows, a navigation rail on medium and expanded windows, and an
/// extended rail with labels from the large class up.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    this.title,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.action,
  });

  /// Shown in an app bar. Leave it null when every page has its own app bar.
  final Widget? title;
  final List<ShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final ShellAction? action;

  @override
  Widget build(BuildContext context) {
    final sizeClass = WindowSizeClass.of(context);
    final action = this.action;

    if (sizeClass == WindowSizeClass.compact) {
      return Scaffold(
        appBar: _appBar(),
        body: body,
        floatingActionButton: action == null
            ? null
            : FloatingActionButton.extended(
                onPressed: action.onPressed,
                icon: Icon(action.icon),
                label: Text(action.label),
              ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
          ],
        ),
      );
    }

    final extended = sizeClass >= WindowSizeClass.large;
    return Scaffold(
      appBar: _appBar(),
      body: Row(
        children: [
          // In landscape the rail sits next to a notch or camera cutout.
          SafeArea(
            right: false,
            child: NavigationRail(
              extended: extended,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              leading: action == null ? null : _railAction(action, extended),
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      ),
    );
  }

  PreferredSizeWidget? _appBar() => title == null ? null : AppBar(title: title);

  Widget _railAction(ShellAction action, bool extended) {
    // An extended rail has room for the label; a narrow one does not.
    return extended
        ? FloatingActionButton.extended(
            elevation: 0,
            onPressed: action.onPressed,
            icon: Icon(action.icon),
            label: Text(action.label),
          )
        : FloatingActionButton(
            elevation: 0,
            tooltip: action.label,
            onPressed: action.onPressed,
            child: Icon(action.icon),
          );
  }
}
// #enddocregion scaffold
