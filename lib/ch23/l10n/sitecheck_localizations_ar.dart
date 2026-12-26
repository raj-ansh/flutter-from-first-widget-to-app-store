// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'sitecheck_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class SiteCheckLocalizationsAr extends SiteCheckLocalizations {
  SiteCheckLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'SiteCheck';

  @override
  String get signInTitle => 'تسجيل الدخول إلى SiteCheck';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get emailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get passwordEmpty => 'أدخل كلمة المرور';

  @override
  String get wrongPassword => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get inspectionsTitle => 'عمليات التفتيش';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get offline => 'لا يوجد اتصال. يُعرض ما هو محفوظ على هذا الجهاز.';

  @override
  String waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقرير بانتظار الإرسال',
      many: '$count تقريرًا بانتظار الإرسال',
      few: '$count تقارير بانتظار الإرسال',
      two: 'تقريران بانتظار الإرسال',
      one: 'تقرير واحد بانتظار الإرسال',
      zero: 'لا توجد تقارير بانتظار الإرسال',
    );
    return '$_temp0';
  }

  @override
  String get sendNow => 'أرسل الآن';

  @override
  String due(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'موعده $dateString';
  }

  @override
  String progress(int answered, int total) {
    return 'تمت الإجابة عن $answered من $total';
  }

  @override
  String status(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'assigned': 'لم يبدأ',
      'inProgress': 'قيد التنفيذ',
      'waiting': 'بانتظار الإرسال',
      'submitted': 'أُرسل',
      'other': 'غير معروف',
    });
    return '$_temp0';
  }

  @override
  String get pass => 'مطابق';

  @override
  String get fail => 'غير مطابق';

  @override
  String get notApplicable => 'لا ينطبق';

  @override
  String get note => 'ما المشكلة؟';

  @override
  String get noteRequired => 'صِف المشكلة';

  @override
  String get submit => 'إرسال';

  @override
  String unanswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال بلا إجابة',
      many: '$count سؤالًا بلا إجابة',
      few: '$count أسئلة بلا إجابة',
      two: 'سؤالان بلا إجابة',
      one: 'سؤال واحد بلا إجابة',
    );
    return '$_temp0';
  }

  @override
  String missingNote(String question) {
    return 'صِف المشكلة: $question';
  }

  @override
  String get sent => 'أُرسل التقرير.';

  @override
  String get queued => 'حُفظ. سيُرسل عند توفر الاتصال.';

  @override
  String get signOutTitle => 'تسجيل الخروج؟';

  @override
  String signOutWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لم يُرسل $count تقرير وستُحذف من هذا الجهاز.',
      many: 'لم يُرسل $count تقريرًا وستُحذف من هذا الجهاز.',
      few: 'لم تُرسل $count تقارير وستُحذف من هذا الجهاز.',
      two: 'لم يُرسل تقريران وسيُحذفان من هذا الجهاز.',
      one: 'لم يُرسل تقرير واحد وسيُحذف من هذا الجهاز.',
    );
    return '$_temp0';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get notFound => 'عملية التفتيش هذه ليست على هذا الجهاز.';

  @override
  String get loadFailed => 'تعذّر تحميل عمليات التفتيش.';

  @override
  String get offlineError => 'لا يوجد اتصال. تحقق من الشبكة وحاول مرة أخرى.';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get saveFailed => 'تعذّر الحفظ على هذا الجهاز.';
}
