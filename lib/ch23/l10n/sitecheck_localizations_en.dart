// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'sitecheck_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SiteCheckLocalizationsEn extends SiteCheckLocalizations {
  SiteCheckLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SiteCheck';

  @override
  String get signInTitle => 'Sign in to SiteCheck';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get passwordEmpty => 'Enter your password';

  @override
  String get wrongPassword => 'The email or password is wrong.';

  @override
  String get inspectionsTitle => 'Inspections';

  @override
  String get signOut => 'Sign out';

  @override
  String get offline => 'Offline. Showing what is saved on this device.';

  @override
  String waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports waiting to be sent',
      one: '1 report waiting to be sent',
    );
    return '$_temp0';
  }

  @override
  String get sendNow => 'Send now';

  @override
  String due(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Due $dateString';
  }

  @override
  String progress(int answered, int total) {
    return '$answered of $total answered';
  }

  @override
  String status(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'assigned': 'Not started',
      'inProgress': 'In progress',
      'waiting': 'Waiting to send',
      'submitted': 'Submitted',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String get pass => 'Pass';

  @override
  String get fail => 'Fail';

  @override
  String get notApplicable => 'N/A';

  @override
  String get note => 'What is wrong?';

  @override
  String get noteRequired => 'Describe the problem';

  @override
  String get submit => 'Submit';

  @override
  String unanswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions have no answer',
      one: '1 question has no answer',
    );
    return '$_temp0';
  }

  @override
  String missingNote(String question) {
    return 'Describe the problem: $question';
  }

  @override
  String get sent => 'Report sent.';

  @override
  String get queued => 'Saved. It will be sent when you are online.';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String signOutWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count reports have not been sent and will be deleted from this device.',
      one: '1 report has not been sent and will be deleted from this device.',
    );
    return '$_temp0';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get notFound => 'This inspection is not on this device.';

  @override
  String get loadFailed => 'Could not load your inspections.';

  @override
  String get offlineError => 'No connection. Check your network and try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get saveFailed => 'Could not save on this device.';
}
