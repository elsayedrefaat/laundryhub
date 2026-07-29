import 'package:get_it/get_it.dart';

import '../../features/auth/data/datasources/auth_datasource.dart';
import '../../features/auth/data/repositories/supabase_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/forgot_password.dart';
import '../../features/auth/domain/usecases/login.dart';
import '../../features/auth/domain/usecases/login_as_guest.dart';
import '../../features/auth/domain/usecases/logout.dart';
import '../../features/auth/domain/usecases/sign_up.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';

/// Auth feature registrations.
///
/// [AuthCubit] is a lazy singleton (not a per-route factory like most cubits)
/// because one auth session is shared by the whole app — it is provided once
/// at the app root and consumed by the router's redirect guard.
void registerAuthModule(GetIt getIt) {
  getIt.registerLazySingleton<AuthDatasource>(() => SupabaseAuthDatasource(getIt()));
  getIt.registerLazySingleton<AuthRepository>(() => SupabaseAuthRepository(getIt()));
  getIt.registerLazySingleton(() => SignUp(getIt()));
  getIt.registerLazySingleton(() => Login(getIt()));
  getIt.registerLazySingleton(() => LoginAsGuest(getIt()));
  getIt.registerLazySingleton(() => Logout(getIt()));
  getIt.registerLazySingleton(() => ForgotPassword(getIt()));
  getIt.registerLazySingleton(
    () => AuthCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt()),
  );
}
