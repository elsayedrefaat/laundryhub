import 'package:get_it/get_it.dart';

import '../../features/profile/data/datasources/profile_datasource.dart';
import '../../features/profile/data/repositories/supabase_profile_repository.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_profile.dart';
import '../../features/profile/domain/usecases/update_language.dart';
import '../../features/profile/domain/usecases/update_profile.dart';
import '../../features/profile/domain/usecases/update_security_settings.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';

/// Profile feature registrations.
void registerProfileModule(GetIt getIt) {
  getIt.registerLazySingleton<ProfileDatasource>(() => SupabaseProfileDatasource(getIt()));
  getIt.registerLazySingleton<ProfileRepository>(() => SupabaseProfileRepository(getIt(), getIt()));
  getIt.registerLazySingleton(() => GetProfile(getIt()));
  getIt.registerLazySingleton(() => UpdateProfile(getIt()));
  getIt.registerLazySingleton(() => UpdateLanguage(getIt()));
  getIt.registerLazySingleton(() => UpdateSecuritySettings(getIt()));
  getIt.registerFactory(() => ProfileCubit(getIt(), getIt(), getIt(), getIt()));
}
