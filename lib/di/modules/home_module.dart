import 'package:get_it/get_it.dart';

import '../../features/home/data/datasources/home_datasource.dart';
import '../../features/home/data/repositories/supabase_home_repository.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/domain/usecases/get_home_data.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';

/// Home feature registrations.
///
/// [HomeCubit] is a lazy singleton (not a per-route factory) because Home
/// lives inside a `StatefulShellRoute.indexedStack` that keeps it mounted for
/// the app's lifetime; a single shared instance also lets other flows (e.g.
/// Create Order after placing an order) refresh it via the same instance the
/// Home tab is already listening to. [SupabaseHomeRepository] depends on the
/// Profile and Addresses repositories, so register this module after them.
void registerHomeModule(GetIt getIt) {
  getIt.registerLazySingleton<HomeDatasource>(() => SupabaseHomeDatasource(getIt()));
  getIt.registerLazySingleton<HomeRepository>(
    () => SupabaseHomeRepository(getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => GetHomeData(getIt()));
  getIt.registerLazySingleton(() => HomeCubit(getIt()));
}
