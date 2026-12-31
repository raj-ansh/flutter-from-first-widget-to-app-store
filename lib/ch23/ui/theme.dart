import 'package:material_ui/material_ui.dart';

import '../../ch11/status_colors.dart';
import '../domain/inspection.dart';

// #docregion colors
/// Colors for checklist answers, built with Chapter 11's [StatusStyle]
/// so that each pair stays readable in light and dark themes.
@immutable
class ResultColors extends ThemeExtension<ResultColors> {
  const ResultColors({
    required this.pass,
    required this.fail,
    required this.notApplicable,
  });

  factory ResultColors.forBrightness(Brightness brightness) => ResultColors(
    pass: StatusStyle.fromSeed(const Color(0xFF2E7D32), brightness),
    fail: StatusStyle.fromSeed(const Color(0xFFC62828), brightness),
    notApplicable: StatusStyle.fromSeed(const Color(0xFF607D8B), brightness),
  );

  final StatusStyle pass;
  final StatusStyle fail;
  final StatusStyle notApplicable;

  StatusStyle forResult(ItemResult result) => switch (result) {
    ItemResult.pass => pass,
    ItemResult.fail => fail,
    ItemResult.notApplicable => notApplicable,
  };

  static ResultColors of(BuildContext context) =>
      Theme.of(context).extension<ResultColors>()!;

  @override
  ResultColors copyWith({
    StatusStyle? pass,
    StatusStyle? fail,
    StatusStyle? notApplicable,
  }) => ResultColors(
    pass: pass ?? this.pass,
    fail: fail ?? this.fail,
    notApplicable: notApplicable ?? this.notApplicable,
  );

  @override
  ResultColors lerp(ResultColors? other, double t) => other == null
      ? this
      : ResultColors(
          pass: StatusStyle.lerp(pass, other.pass, t),
          fail: StatusStyle.lerp(fail, other.fail, t),
          notApplicable: StatusStyle.lerp(
            notApplicable,
            other.notApplicable,
            t,
          ),
        );
}
// #enddocregion colors

// #docregion theme
/// SiteCheck's theme: a teal scheme, readable outdoors, with large
/// touch targets for gloved hands.
ThemeData siteCheckTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF00696B),
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    extensions: [ResultColors.forBrightness(brightness)],
    visualDensity: VisualDensity.standard, // not compact, even on desktop
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 48))),
    ),
    cardTheme: const CardThemeData(margin: EdgeInsets.zero),
  );
}
// #enddocregion theme
