import '../../../../core/localization/app_localizations.dart';

/// Field validators for the auth forms. Each returns an error message string
/// when the value is invalid, or `null` when it is acceptable — the shape
/// [FormFieldValidator] expects. [l10n] is the caller's `context.l10n`, so
/// every message is localized.
abstract final class AuthValidators {
  /// Requires a non-blank value, e.g. "Full name is required".
  static String? required(AppLocalizations l10n, String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return l10n.t('validator_required', params: {'label': label});
    }
    return null;
  }

  /// Requires a non-blank password of at least [minLength] characters.
  static String? password(AppLocalizations l10n, String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) return l10n.t('validator_password_required');
    if (value.length < minLength) {
      return l10n.t('validator_password_min_length', params: {'min': '$minLength'});
    }
    return null;
  }

  /// Requires a non-blank confirmation that matches [original].
  static String? confirmPassword(AppLocalizations l10n, String? value, String original) {
    if (value == null || value.isEmpty) return l10n.t('validator_confirm_password_required');
    if (value != original) return l10n.t('validator_passwords_dont_match');
    return null;
  }
}
