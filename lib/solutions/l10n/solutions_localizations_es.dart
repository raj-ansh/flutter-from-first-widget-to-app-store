// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'solutions_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class SolutionsLocalizationsEs extends SolutionsLocalizations {
  SolutionsLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get removeAll => 'Quitar todo';

  @override
  String get removeAllTitle => '¿Quitar todo?';

  @override
  String removeAllMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Los $count artículos se quitarán del carrito.',
      one: 'El artículo se quitará del carrito.',
    );
    return '$_temp0';
  }

  @override
  String get remove => 'Quitar';

  @override
  String itemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos quitados',
      one: '$count artículo quitado',
    );
    return '$_temp0';
  }
}
