// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get cartTitle => 'Tu carrito';

  @override
  String cartItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
      zero: 'Tu carrito está vacío',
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

    return 'Llega el $dateString';
  }

  @override
  String orderStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'open': 'Abierto',
      'packed': 'Empaquetado',
      'shipped': 'Enviado',
      'delivered': 'Entregado',
      'other': 'Desconocido',
    });
    return '$_temp0';
  }

  @override
  String quantity(int quantity) {
    return 'Cantidad: $quantity';
  }

  @override
  String increaseQuantity(String product) {
    return 'Aumentar la cantidad de $product';
  }

  @override
  String decreaseQuantity(String product) {
    return 'Reducir la cantidad de $product';
  }

  @override
  String get checkout => 'Finalizar compra';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del sistema';
}
