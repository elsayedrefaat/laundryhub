import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin accessor for the initialized Supabase client.
///
/// `Supabase.initialize` must have completed (in `main`) before [client] is
/// read. Data sources take a [SupabaseClient] via their constructor (injected
/// from `get_it`) rather than reaching through this accessor directly, so they
/// stay testable; this exists for the DI registration and any bootstrap-time
/// access.
abstract final class AppSupabase {
  /// The singleton [SupabaseClient] created by `Supabase.initialize`.
  static SupabaseClient get client => Supabase.instance.client;

  /// Convenience accessor for the auth sub-client.
  static GoTrueClient get auth => client.auth;
}
