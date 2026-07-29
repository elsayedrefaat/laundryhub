import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized, typed access to environment configuration loaded from `.env`
/// by `flutter_dotenv`. This is the ONLY place the app reads `dotenv` directly
/// — everywhere else should go through [Env] so the keys live in one spot and
/// a missing value fails with a clear message.
///
/// `.env` must be loaded (via `dotenv.load`) in `main` before any getter here
/// is read.
abstract final class Env {
  static String get supabaseUrl => _require('SUPABASE_URL');
  static String get supabasePublishableKey => _require('SUPABASE_ANON_KEY');

  /// Reads [key] from the loaded environment, throwing a descriptive
  /// [StateError] when it is missing or empty so a misconfigured build fails
  /// loudly at startup instead of with an opaque error later.
  static String _require(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw StateError('Missing environment variable "$key". Add it to .env (see .env.EXAMPLE).');
    }
    return value;
  }
}
