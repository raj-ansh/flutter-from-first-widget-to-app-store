import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'solutions_localizations_ar.dart';
import 'solutions_localizations_en.dart';
import 'solutions_localizations_es.dart';
import 'solutions_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of SolutionsLocalizations
/// returned by `SolutionsLocalizations.of(context)`.
///
/// Applications need to include `SolutionsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/solutions_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: SolutionsLocalizations.localizationsDelegates,
///   supportedLocales: SolutionsLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the SolutionsLocalizations.supportedLocales
/// property.
abstract class SolutionsLocalizations {
  SolutionsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static SolutionsLocalizations of(BuildContext context) {
    return Localizations.of<SolutionsLocalizations>(
      context,
      SolutionsLocalizations,
    )!;
  }

  static const LocalizationsDelegate<SolutionsLocalizations> delegate =
      _SolutionsLocalizationsDelegate();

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
    Locale('fr'),
  ];

  /// Button in the cart's app bar that empties the cart.
  ///
  /// In en, this message translates to:
  /// **'Remove all'**
  String get removeAll;

  /// Title of the dialog that confirms emptying the cart.
  ///
  /// In en, this message translates to:
  /// **'Remove everything?'**
  String get removeAllTitle;

  /// Body of the confirmation dialog. count is at least 1.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The item will be removed from your cart.} other{All {count} items will be removed from your cart.}}'**
  String removeAllMessage(int count);

  /// The dialog's button that empties the cart.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Snack bar after emptying the cart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} item removed} other{{count} items removed}}'**
  String itemsRemoved(int count);
}

class _SolutionsLocalizationsDelegate
    extends LocalizationsDelegate<SolutionsLocalizations> {
  const _SolutionsLocalizationsDelegate();

  @override
  Future<SolutionsLocalizations> load(Locale locale) {
    return SynchronousFuture<SolutionsLocalizations>(
      lookupSolutionsLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_SolutionsLocalizationsDelegate old) => false;
}

SolutionsLocalizations lookupSolutionsLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return SolutionsLocalizationsAr();
    case 'en':
      return SolutionsLocalizationsEn();
    case 'es':
      return SolutionsLocalizationsEs();
    case 'fr':
      return SolutionsLocalizationsFr();
  }

  throw FlutterError(
    'SolutionsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
