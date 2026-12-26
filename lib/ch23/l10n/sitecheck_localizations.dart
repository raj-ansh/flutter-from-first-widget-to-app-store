import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'sitecheck_localizations_ar.dart';
import 'sitecheck_localizations_en.dart';
import 'sitecheck_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of SiteCheckLocalizations
/// returned by `SiteCheckLocalizations.of(context)`.
///
/// Applications need to include `SiteCheckLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/sitecheck_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: SiteCheckLocalizations.localizationsDelegates,
///   supportedLocales: SiteCheckLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the SiteCheckLocalizations.supportedLocales
/// property.
abstract class SiteCheckLocalizations {
  SiteCheckLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static SiteCheckLocalizations of(BuildContext context) {
    return Localizations.of<SiteCheckLocalizations>(
      context,
      SiteCheckLocalizations,
    )!;
  }

  static const LocalizationsDelegate<SiteCheckLocalizations> delegate =
      _SiteCheckLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SiteCheck'**
  String get appTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to SiteCheck'**
  String get signInTitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @passwordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordEmpty;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The email or password is wrong.'**
  String get wrongPassword;

  /// No description provided for @inspectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspections'**
  String get inspectionsTitle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing what is saved on this device.'**
  String get offline;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 report waiting to be sent} other{{count} reports waiting to be sent}}'**
  String waiting(int count);

  /// No description provided for @sendNow.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get sendNow;

  /// When the inspection must be done, for example 'Due Mon, Jan 11'.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String due(DateTime date);

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} answered'**
  String progress(int answered, int total);

  /// The name of an InspectionStatus value.
  ///
  /// In en, this message translates to:
  /// **'{status, select, assigned{Not started} inProgress{In progress} waiting{Waiting to send} submitted{Submitted} other{Unknown}}'**
  String status(String status);

  /// No description provided for @pass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get pass;

  /// No description provided for @fail.
  ///
  /// In en, this message translates to:
  /// **'Fail'**
  String get fail;

  /// Short label: the question does not apply to this site.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notApplicable;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get note;

  /// No description provided for @noteRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get noteRequired;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @unanswered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question has no answer} other{{count} questions have no answer}}'**
  String unanswered(int count);

  /// No description provided for @missingNote.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem: {question}'**
  String missingNote(String question);

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Report sent.'**
  String get sent;

  /// No description provided for @queued.
  ///
  /// In en, this message translates to:
  /// **'Saved. It will be sent when you are online.'**
  String get queued;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutWarning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 report has not been sent and will be deleted from this device.} other{{count} reports have not been sent and will be deleted from this device.}}'**
  String signOutWarning(int count);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'This inspection is not on this device.'**
  String get notFound;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your inspections.'**
  String get loadFailed;

  /// No description provided for @offlineError.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your network and try again.'**
  String get offlineError;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save on this device.'**
  String get saveFailed;
}

class _SiteCheckLocalizationsDelegate
    extends LocalizationsDelegate<SiteCheckLocalizations> {
  const _SiteCheckLocalizationsDelegate();

  @override
  Future<SiteCheckLocalizations> load(Locale locale) {
    return SynchronousFuture<SiteCheckLocalizations>(
      lookupSiteCheckLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_SiteCheckLocalizationsDelegate old) => false;
}

SiteCheckLocalizations lookupSiteCheckLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return SiteCheckLocalizationsAr();
    case 'en':
      return SiteCheckLocalizationsEn();
    case 'es':
      return SiteCheckLocalizationsEs();
  }

  throw FlutterError(
    'SiteCheckLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
