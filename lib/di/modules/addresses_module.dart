import 'package:get_it/get_it.dart';

import '../../features/addresses/data/datasources/addresses_datasource.dart';
import '../../features/addresses/data/repositories/supabase_addresses_repository.dart';
import '../../features/addresses/domain/repositories/addresses_repository.dart';
import '../../features/addresses/domain/usecases/delete_address.dart';
import '../../features/addresses/domain/usecases/get_default_address.dart';
import '../../features/addresses/domain/usecases/get_saved_addresses.dart';
import '../../features/addresses/domain/usecases/save_address.dart';
import '../../features/addresses/domain/usecases/set_default_address.dart';
import '../../features/addresses/presentation/cubit/addresses_cubit.dart';

/// Addresses feature registrations. Register before Create Order, which
/// depends on [GetDefaultAddress] to source a real address id for submission.
void registerAddressesModule(GetIt getIt) {
  getIt.registerLazySingleton<AddressesDatasource>(() => SupabaseAddressesDatasource(getIt()));
  getIt.registerLazySingleton<AddressesRepository>(
    () => SupabaseAddressesRepository(getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => GetSavedAddresses(getIt()));
  getIt.registerLazySingleton(() => GetDefaultAddress(getIt()));
  getIt.registerLazySingleton(() => SaveAddress(getIt()));
  getIt.registerLazySingleton(() => DeleteAddress(getIt()));
  getIt.registerLazySingleton(() => SetDefaultAddress(getIt()));
  getIt.registerFactory(() => AddressesCubit(getIt(), getIt()));
}
