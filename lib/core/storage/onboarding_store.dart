import 'package:shared_preferences/shared_preferences.dart';

/// Device-local persistence for the "has the user finished onboarding once"
/// flag. Onboarding is a first-launch-only experience, so the flag is stored
/// on the device (via [SharedPreferences]) rather than server-side — it must
/// work before any account exists.
///
/// [SharedPreferences] is awaited once at startup (see `main.dart`) so reads
/// here are synchronous, which lets the router's `redirect` consult the flag
/// without an async gap.
class OnboardingStore {
  OnboardingStore(this._prefs);

  final SharedPreferences _prefs;

  static const _seenKey = 'has_seen_onboarding';

  /// Whether the user has completed (or skipped) onboarding at least once.
  bool get hasSeenOnboarding => _prefs.getBool(_seenKey) ?? false;

  /// Records that onboarding has been seen. Called when the user finishes or
  /// skips the onboarding flow.
  Future<void> markSeen() => _prefs.setBool(_seenKey, true);
}
