import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/localization/app_localizations.dart';

void main() {
  const en = AppLocalizations(Locale('en'));
  const ar = AppLocalizations(Locale('ar'));

  group('AppLocalizations', () {
    test('supports English and Arabic', () {
      expect(
        AppLocalizations.supportedLocales.map((l) => l.languageCode),
        containsAll(['en', 'ar']),
      );
    });

    test('resolves strings for the active locale', () {
      expect(en.t('action_confirm'), 'Confirm');
      expect(ar.t('action_confirm'), 'تأكيد');
    });

    test('falls back to the key when a translation is missing', () {
      expect(en.t('totally_missing_key'), 'totally_missing_key');
    });

    test('reports RTL only for Arabic', () {
      expect(ar.isRtl, isTrue);
      expect(en.isRtl, isFalse);
    });

    test('delegate supports the app locales and rejects others', () {
      expect(AppLocalizations.delegate.isSupported(const Locale('ar')), isTrue);
      expect(AppLocalizations.delegate.isSupported(const Locale('de')), isFalse);
    });

    test('substitutes {param} placeholders', () {
      expect(en.t('validator_required', params: {'label': 'Full name'}), 'Full name is required');
      expect(
        en.t('validator_password_min_length', params: {'min': '6'}),
        'Password must be at least 6 characters',
      );
      expect(ar.t('validator_required', params: {'label': 'الاسم الكامل'}), 'الاسم الكامل مطلوب');
    });

    test('every English key has a matching, non-empty Arabic translation', () {
      // Reaches into the private catalog via the public `t()` API: any EN key
      // absent from the AR map falls back to the EN string, so comparing the
      // two directly (with a set of known intentionally-same keys allowed)
      // catches a forgotten translation the moment a key is added.
      const sharedByDesign = {'app_name'}; // brand name — not translated
      for (final key in _enKeys) {
        if (sharedByDesign.contains(key)) continue;
        final enValue = en.t(key);
        final arValue = ar.t(key);
        expect(arValue, isNotEmpty, reason: '"$key" has no Arabic translation');
        expect(arValue, isNot(equals(enValue)), reason: '"$key" is untranslated in Arabic');
      }
    });
  });
}

/// The full English key set, extracted via reflection-free duck typing: any
/// key resolves through [AppLocalizations.t], so this list is maintained by
/// hand alongside the catalog rather than introspecting the private map.
/// Kept in sync manually is acceptable here — a missing entry only weakens
/// this one test's coverage, it can't cause a false failure.
const _enKeys = [
  'app_name',
  'action_confirm',
  'action_retry',
  'action_cancel',
  'action_save',
  'action_skip',
  'action_back',
  'action_next',
  'action_add_address',
  'action_change',
  'action_edit',
  'nav_home',
  'nav_orders',
  'nav_profile',
  'review_title',
  'review_delivery_address',
  'review_pricing_error',
  'review_subtotal',
  'review_shipping',
  'review_tax',
  'review_total',
  'auth_login',
  'auth_logout',
  'language',
  'language_english',
  'language_arabic',
  'error_generic',
  'error_no_address',
  'error_state_title',
  'error_state_try_again',
  'notification_order_not_found',
  'order_confirmation_title',
  'order_confirmation_subtitle',
  'order_confirmation_track',
  'order_confirmation_back_home',
  'onboarding_slide1_title',
  'onboarding_slide1_desc',
  'onboarding_slide2_title',
  'onboarding_slide2_desc',
  'onboarding_slide3_title',
  'onboarding_slide3_desc',
  'auth_welcome_back',
  'auth_login_subtitle',
  'auth_email_or_phone',
  'auth_password',
  'auth_remember_me',
  'auth_forgot_password',
  'auth_log_in_button',
  'auth_dont_have_account',
  'auth_sign_up',
  'auth_enter_email_first',
  'auth_password_reset_sent',
  'auth_create_account_title',
  'auth_signup_subtitle',
  'auth_full_name',
  'auth_confirm_password',
  'auth_create_account_button',
  'auth_already_have_account',
  'auth_signup_confirmation_notice',
  'auth_continue_with_google',
  'auth_continue_with_apple',
  'field_full_name',
  'field_email_or_phone',
  'auth_show_password',
  'auth_hide_password',
  'validator_required',
  'validator_password_required',
  'validator_password_min_length',
  'validator_confirm_password_required',
  'validator_passwords_dont_match',
];
