// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'solutions_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class SolutionsLocalizationsAr extends SolutionsLocalizations {
  SolutionsLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get removeAll => 'إزالة الكل';

  @override
  String get removeAllTitle => 'هل تريد إزالة كل شيء؟';

  @override
  String removeAllMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ستتم إزالة $count منتج من سلتك.',
      many: 'ستتم إزالة $count منتجًا من سلتك.',
      few: 'ستتم إزالة $count منتجات من سلتك.',
      two: 'ستتم إزالة المنتجين من سلتك.',
      one: 'ستتم إزالة المنتج من سلتك.',
    );
    return '$_temp0';
  }

  @override
  String get remove => 'إزالة';

  @override
  String itemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إزالة $count منتج',
      many: 'تمت إزالة $count منتجًا',
      few: 'تمت إزالة $count منتجات',
      two: 'تمت إزالة منتجين',
      one: 'تمت إزالة منتج واحد',
      zero: 'لم تتم إزالة أي منتج',
    );
    return '$_temp0';
  }
}
