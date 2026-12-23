// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cartTitle => 'Your cart';

  @override
  String cartItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'Your cart is empty',
    );
    return '$_temp0';
  }

  @override
  String cartTotal(double total) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.simpleCurrency(locale: localeName, name: 'USD');
    final String totalString = totalNumberFormat.format(total);

    return 'Total: $totalString';
  }

  @override
  String deliveryEstimate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Arrives $dateString';
  }

  @override
  String orderStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'open': 'Open',
      'packed': 'Packed',
      'shipped': 'Shipped',
      'delivered': 'Delivered',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String quantity(int quantity) {
    return 'Quantity: $quantity';
  }

  @override
  String increaseQuantity(String product) {
    return 'Increase quantity of $product';
  }

  @override
  String decreaseQuantity(String product) {
    return 'Decrease quantity of $product';
  }

  @override
  String get checkout => 'Check out';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'System language';
}
