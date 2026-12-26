// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'solutions_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SolutionsLocalizationsEn extends SolutionsLocalizations {
  SolutionsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get removeAll => 'Remove all';

  @override
  String get removeAllTitle => 'Remove everything?';

  @override
  String removeAllMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count items will be removed from your cart.',
      one: 'The item will be removed from your cart.',
    );
    return '$_temp0';
  }

  @override
  String get remove => 'Remove';

  @override
  String itemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items removed',
      one: '$count item removed',
    );
    return '$_temp0';
  }
}
