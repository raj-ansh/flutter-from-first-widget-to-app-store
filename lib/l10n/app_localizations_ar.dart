// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get cartTitle => 'سلة التسوق';

  @override
  String cartItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'السلة فارغة',
    );
    return '$_temp0';
  }

  @override
  String cartTotal(double total) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.simpleCurrency(locale: localeName, name: 'USD');
    final String totalString = totalNumberFormat.format(total);

    return 'الإجمالي: $totalString';
  }

  @override
  String deliveryEstimate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'موعد الوصول: $dateString';
  }

  @override
  String orderStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'open': 'مفتوح',
      'packed': 'تم التغليف',
      'shipped': 'تم الشحن',
      'delivered': 'تم التسليم',
      'other': 'غير معروف',
    });
    return '$_temp0';
  }

  @override
  String quantity(int quantity) {
    return 'الكمية: $quantity';
  }

  @override
  String increaseQuantity(String product) {
    return 'زيادة كمية $product';
  }

  @override
  String decreaseQuantity(String product) {
    return 'تقليل كمية $product';
  }

  @override
  String get checkout => 'إتمام الشراء';

  @override
  String get language => 'اللغة';

  @override
  String get systemLanguage => 'لغة النظام';
}
