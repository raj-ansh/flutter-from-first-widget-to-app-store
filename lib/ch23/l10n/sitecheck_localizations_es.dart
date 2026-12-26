// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'sitecheck_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class SiteCheckLocalizationsEs extends SiteCheckLocalizations {
  SiteCheckLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'SiteCheck';

  @override
  String get signInTitle => 'Inicia sesión en SiteCheck';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get emailInvalid => 'Escribe un correo electrónico válido';

  @override
  String get passwordEmpty => 'Escribe tu contraseña';

  @override
  String get wrongPassword => 'El correo o la contraseña no son correctos.';

  @override
  String get inspectionsTitle => 'Inspecciones';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get offline =>
      'Sin conexión. Se muestra lo guardado en este dispositivo.';

  @override
  String waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count informes pendientes de envío',
      one: '1 informe pendiente de envío',
    );
    return '$_temp0';
  }

  @override
  String get sendNow => 'Enviar ahora';

  @override
  String due(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Vence el $dateString';
  }

  @override
  String progress(int answered, int total) {
    return '$answered de $total respondidas';
  }

  @override
  String status(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'assigned': 'Sin empezar',
      'inProgress': 'En curso',
      'waiting': 'Pendiente de envío',
      'submitted': 'Enviada',
      'other': 'Desconocido',
    });
    return '$_temp0';
  }

  @override
  String get pass => 'Cumple';

  @override
  String get fail => 'No cumple';

  @override
  String get notApplicable => 'N/A';

  @override
  String get note => '¿Qué está mal?';

  @override
  String get noteRequired => 'Describe el problema';

  @override
  String get submit => 'Enviar';

  @override
  String unanswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas sin respuesta',
      one: '1 pregunta sin respuesta',
    );
    return '$_temp0';
  }

  @override
  String missingNote(String question) {
    return 'Describe el problema: $question';
  }

  @override
  String get sent => 'Informe enviado.';

  @override
  String get queued => 'Guardado. Se enviará cuando tengas conexión.';

  @override
  String get signOutTitle => '¿Cerrar sesión?';

  @override
  String signOutWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count informes no se han enviado y se borrarán de este dispositivo.',
      one: '1 informe no se ha enviado y se borrará de este dispositivo.',
    );
    return '$_temp0';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get notFound => 'Esta inspección no está en este dispositivo.';

  @override
  String get loadFailed => 'No se pudieron cargar tus inspecciones.';

  @override
  String get offlineError =>
      'Sin conexión. Revisa tu red e inténtalo de nuevo.';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get saveFailed => 'No se pudo guardar en este dispositivo.';
}
