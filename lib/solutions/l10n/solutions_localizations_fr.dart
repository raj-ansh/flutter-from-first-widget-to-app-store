// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'solutions_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class SolutionsLocalizationsFr extends SolutionsLocalizations {
  SolutionsLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get removeAll => 'Tout retirer';

  @override
  String get removeAllTitle => 'Tout retirer ?';

  @override
  String removeAllMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count articles seront retirés du panier.',
      one: 'L’article sera retiré du panier.',
    );
    return '$_temp0';
  }

  @override
  String get remove => 'Retirer';

  @override
  String itemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles retirés',
      one: '$count article retiré',
    );
    return '$_temp0';
  }
}
