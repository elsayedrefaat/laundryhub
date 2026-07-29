import 'package:flutter/widgets.dart';

/// Lightweight, codegen-free localization catalog for English and Arabic.
///
/// A hand-rolled [LocalizationsDelegate] is used deliberately instead of
/// `gen_l10n`/ARB generation so the project stays buildable without a
/// `flutter gen-l10n` step (matching the same "no build_runner" constraint the
/// data models follow). New strings are added to the [_values] maps below.
///
/// Access in widgets via `AppLocalizations.of(context).t('key')` or the
/// `context.l10n` extension.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [Locale('en'), Locale('ar')];

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('en'));
  }

  /// Whether the active locale is right-to-left. Used where a widget needs to
  /// branch on direction beyond what [Directionality] handles automatically.
  bool get isRtl => locale.languageCode == 'ar';

  /// Looks up [key] for the active locale, falling back to English, then to
  /// the key itself so a missing translation is visible rather than blank.
  ///
  /// [params], if given, substitutes `{name}` placeholders in the resolved
  /// string with `params['name']` — e.g. `t('validator_min_length', params:
  /// {'min': '6'})` for "Must be at least {min} characters".
  String t(String key, {Map<String, String>? params}) {
    final table = _values[locale.languageCode] ?? _values['en']!;
    var value = table[key] ?? _values['en']![key] ?? key;
    params?.forEach((name, replacement) {
      value = value.replaceAll('{$name}', replacement);
    });
    return value;
  }

  // Representative catalog. The full string migration (extracting every
  // hardcoded UI literal into these maps) is tracked in docs/TECH_DEBT.md.
  static const Map<String, Map<String, String>> _values = {
    'en': {
      'app_name': 'Cleanzy',
      'action_confirm': 'Confirm',
      'action_retry': 'Retry',
      'action_cancel': 'Cancel',
      'action_save': 'Save',
      'action_skip': 'Skip',
      'action_back': 'Back',
      'action_next': 'Next',
      'action_add_address': 'Add Address',
      'action_change': 'Change',
      'action_edit': 'Edit',
      'nav_home': 'Home',
      'nav_orders': 'Orders',
      'nav_profile': 'Profile',
      'review_title': 'Review Order',
      'review_delivery_address': 'Delivery Address',
      'review_pricing_error': "Couldn't load pricing.",
      'review_subtotal': 'Subtotal',
      'review_shipping': 'Shipping',
      'review_tax': 'Tax',
      'review_total': 'Total',
      'auth_login': 'Log in',
      'auth_logout': 'Log out',
      'language': 'Language',
      'language_english': 'English',
      'language_arabic': 'Arabic',
      'error_generic': 'Something went wrong. Please try again.',
      'error_no_address': 'Add a delivery address before you can place this order.',
      'error_state_title': 'Something went wrong',
      'error_state_try_again': 'Try Again',
      'notification_order_not_found': 'This order could no longer be found.',

      // Create Order — confirmation dialog
      'order_confirmation_title': 'Order Placed Successfully',
      'order_confirmation_subtitle': 'Your appointment is confirmed.',
      'order_confirmation_track': 'Track Your Order',
      'order_confirmation_back_home': 'Back To home',

      // Onboarding
      'onboarding_slide1_title': 'Fresh Clothes, Zero Hassle',
      'onboarding_slide1_desc': 'Schedule a pickup anytime. Cleanzy takes care of the rest.',
      'onboarding_slide2_title': 'Real-Time Tracking',
      'onboarding_slide2_desc': 'Track your order and receive instant status updates.',
      'onboarding_slide3_title': 'Perfectly Clean, Every Time',
      'onboarding_slide3_desc': 'Enjoy fresh, neatly folded clothes without the hassle.',

      // Auth — Login
      'auth_welcome_back': 'Welcome Back!',
      'auth_login_subtitle': 'Log in to continue with Cleanzy',
      'auth_email_or_phone': 'Email or Phone',
      'auth_password': 'Password',
      'auth_remember_me': 'Remember me',
      'auth_forgot_password': 'Forgot Password?',
      'auth_log_in_button': 'Log In',
      'auth_dont_have_account': "Don't have an account?",
      'auth_sign_up': 'Sign Up',
      'auth_enter_email_first': 'Enter your email above first.',
      'auth_password_reset_sent': 'Password reset email sent.',

      // Auth — Sign up
      'auth_create_account_title': 'Create Account',
      'auth_signup_subtitle': 'Join us and make laundry simple and fast',
      'auth_full_name': 'Full Name',
      'auth_confirm_password': 'Confirm Password',
      'auth_create_account_button': 'Create Account',
      'auth_already_have_account': 'Already have an account?',
      'auth_signup_confirmation_notice':
          'Your account has been created. Please check your email to verify your account before signing in.',

      // Auth — social
      'auth_continue_with_google': 'Continue with Google',
      'auth_continue_with_apple': 'Continue with Apple',

      // Field labels (used both as hints and as the {label} in validator messages)
      'field_full_name': 'Full name',
      'field_email_or_phone': 'Email or phone',
      'auth_show_password': 'Show password',
      'auth_hide_password': 'Hide password',

      // Validators
      'validator_required': '{label} is required',
      'validator_password_required': 'Password is required',
      'validator_password_min_length': 'Password must be at least {min} characters',
      'validator_confirm_password_required': 'Please confirm your password',
      'validator_passwords_dont_match': 'Passwords do not match',
    },
    'ar': {
      'app_name': 'كلينزي',
      'action_confirm': 'تأكيد',
      'action_retry': 'إعادة المحاولة',
      'action_cancel': 'إلغاء',
      'action_save': 'حفظ',
      'action_skip': 'تخطّي',
      'action_back': 'رجوع',
      'action_next': 'التالي',
      'action_add_address': 'إضافة عنوان',
      'action_change': 'تغيير',
      'action_edit': 'تعديل',
      'nav_home': 'الرئيسية',
      'nav_orders': 'الطلبات',
      'nav_profile': 'الملف الشخصي',
      'review_title': 'مراجعة الطلب',
      'review_delivery_address': 'عنوان التوصيل',
      'review_pricing_error': 'تعذّر تحميل التسعير.',
      'review_subtotal': 'المجموع الفرعي',
      'review_shipping': 'الشحن',
      'review_tax': 'الضريبة',
      'review_total': 'الإجمالي',
      'auth_login': 'تسجيل الدخول',
      'auth_logout': 'تسجيل الخروج',
      'language': 'اللغة',
      'language_english': 'الإنجليزية',
      'language_arabic': 'العربية',
      'error_generic': 'حدث خطأ ما. يرجى المحاولة مرة أخرى.',
      'error_no_address': 'أضف عنوان توصيل قبل أن تتمكن من تقديم هذا الطلب.',
      'error_state_title': 'حدث خطأ ما',
      'error_state_try_again': 'إعادة المحاولة',
      'notification_order_not_found': 'لم يعد بالإمكان العثور على هذا الطلب.',

      // Create Order — confirmation dialog
      'order_confirmation_title': 'تم تقديم الطلب بنجاح',
      'order_confirmation_subtitle': 'تم تأكيد موعدك.',
      'order_confirmation_track': 'تتبع طلبك',
      'order_confirmation_back_home': 'العودة للرئيسية',

      // Onboarding
      'onboarding_slide1_title': 'ملابس نظيفة، بدون أي عناء',
      'onboarding_slide1_desc': 'حدد موعد استلام في أي وقت، وكلينزي تتكفل بالباقي.',
      'onboarding_slide2_title': 'تتبع لحظي بالحظة',
      'onboarding_slide2_desc': 'تابع طلبك واستلم تحديثات فورية عن حالته.',
      'onboarding_slide3_title': 'نظافة مثالية، في كل مرة',
      'onboarding_slide3_desc': 'استمتع بملابس نظيفة ومطوية بعناية دون أي متاعب.',

      // Auth — Login
      'auth_welcome_back': 'أهلاً بعودتك!',
      'auth_login_subtitle': 'سجّل الدخول لمتابعة استخدام كلينزي',
      'auth_email_or_phone': 'البريد الإلكتروني أو الهاتف',
      'auth_password': 'كلمة المرور',
      'auth_remember_me': 'تذكرني',
      'auth_forgot_password': 'نسيت كلمة المرور؟',
      'auth_log_in_button': 'تسجيل الدخول',
      'auth_dont_have_account': 'ليس لديك حساب؟',
      'auth_sign_up': 'إنشاء حساب',
      'auth_enter_email_first': 'أدخل بريدك الإلكتروني أعلاه أولاً.',
      'auth_password_reset_sent': 'تم إرسال بريد إعادة تعيين كلمة المرور.',

      // Auth — Sign up
      'auth_create_account_title': 'إنشاء حساب',
      'auth_signup_subtitle': 'انضم إلينا واجعل غسيل ملابسك أسهل وأسرع',
      'auth_full_name': 'الاسم الكامل',
      'auth_confirm_password': 'تأكيد كلمة المرور',
      'auth_create_account_button': 'إنشاء حساب',
      'auth_already_have_account': 'لديك حساب بالفعل؟',
      'auth_signup_confirmation_notice':
          'تم إنشاء حسابك. يرجى مراجعة بريدك الإلكتروني لتفعيل حسابك قبل تسجيل الدخول.',

      // Auth — social
      'auth_continue_with_google': 'المتابعة عبر جوجل',
      'auth_continue_with_apple': 'المتابعة عبر آبل',

      // Field labels
      'field_full_name': 'الاسم الكامل',
      'field_email_or_phone': 'البريد الإلكتروني أو الهاتف',
      'auth_show_password': 'إظهار كلمة المرور',
      'auth_hide_password': 'إخفاء كلمة المرور',

      // Validators
      'validator_required': '{label} مطلوب',
      'validator_password_required': 'كلمة المرور مطلوبة',
      'validator_password_min_length': 'يجب ألا تقل كلمة المرور عن {min} أحرف',
      'validator_confirm_password_required': 'يرجى تأكيد كلمة المرور',
      'validator_passwords_dont_match': 'كلمتا المرور غير متطابقتين',
    },
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

/// Ergonomic accessor: `context.l10n.t('key')`.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
