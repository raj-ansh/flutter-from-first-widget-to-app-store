import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

// #docregion flags
/// Call from main() while you investigate. The flags work only in debug
/// builds; remove the call when you are done.
void turnOnDebugFlags() {
  debugPaintSizeEnabled = true; // boxes, padding and alignment
  debugRepaintRainbowEnabled = true; // a new color on every repaint
  debugPrintRebuildDirtyWidgets = true; // print every rebuilt widget
  debugInvertOversizedImages = true; // flip images decoded too large
  timeDilation = 5; // animations five times slower
}
// #enddocregion flags

/// Puts every flag back to its default.
void turnOffDebugFlags() {
  debugPaintSizeEnabled = false;
  debugRepaintRainbowEnabled = false;
  debugPrintRebuildDirtyWidgets = false;
  debugInvertOversizedImages = false;
  timeDilation = 1;
}
