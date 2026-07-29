import 'package:shared_preferences/shared_preferences.dart';

/// Device-local persistence for the user's chosen locale so the language
/// choice survives restarts. Stored as a language code (`en` / `ar`).
class LocaleStore {
  LocaleStore(this._prefs);

  final SharedPreferences _prefs;

  static const _localeKey = 'app_locale';

  /// The saved language code, or `null` if the user has not chosen one (in
  /// which case the app follows the platform locale where supported).
  String? get languageCode => _prefs.getString(_localeKey);

  Future<void> save(String languageCode) => _prefs.setString(_localeKey, languageCode);
}
