import 'package:flutter/widgets.dart';

// #docregion classes
/// The Material 3 window size classes, by window width in logical pixels.
enum WindowSizeClass {
  compact(0), // phones in portrait
  medium(600), // tablets in portrait, foldables
  expanded(840), // tablets in landscape, small desktop windows
  large(1200), // desktop windows
  extraLarge(1600); // wide desktop windows

  const WindowSizeClass(this.minWidth);

  final double minWidth;

  static WindowSizeClass fromWidth(double width) =>
      values.lastWhere((sizeClass) => width >= sizeClass.minWidth);

  /// The class of the window that contains [context]. Rebuilds the caller
  /// only when the window size changes.
  static WindowSizeClass of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  bool operator >=(WindowSizeClass other) => index >= other.index;
}
// #enddocregion classes
