import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_client.dart';

/// Core, cross-feature infrastructure shared by every Supabase-backed data
/// source. Registered first (see `injection_container.dart`).
void registerCoreModule(GetIt getIt) {
  getIt.registerLazySingleton<SupabaseClient>(() => AppSupabase.client);
}
