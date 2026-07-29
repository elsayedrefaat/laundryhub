import 'package:get_it/get_it.dart';

import '../../features/create_order/data/datasources/create_order_datasource.dart';
import '../../features/create_order/data/repositories/supabase_create_order_repository.dart';
import '../../features/create_order/domain/repositories/create_order_repository.dart';
import '../../features/create_order/domain/usecases/get_bag_options.dart';
import '../../features/create_order/domain/usecases/get_pricing_settings.dart';
import '../../features/create_order/domain/usecases/get_service_options.dart';
import '../../features/create_order/domain/usecases/get_special_items.dart';
import '../../features/create_order/domain/usecases/submit_order.dart';
import '../../features/create_order/domain/usecases/validate_promo_code.dart';
import '../../features/create_order/presentation/cubit/create_order_cubit.dart';

/// Create Order feature registrations.
void registerCreateOrderModule(GetIt getIt) {
  getIt.registerLazySingleton<CreateOrderDatasource>(() => SupabaseCreateOrderDatasource(getIt()));
  getIt.registerLazySingleton<CreateOrderRepository>(() => SupabaseCreateOrderRepository(getIt()));
  getIt.registerLazySingleton(() => GetServiceOptions(getIt()));
  getIt.registerLazySingleton(() => GetBagOptions(getIt()));
  getIt.registerLazySingleton(() => GetSpecialItems(getIt()));
  getIt.registerLazySingleton(() => ValidatePromoCode(getIt()));
  getIt.registerLazySingleton(() => GetPricingSettings(getIt()));
  getIt.registerLazySingleton(() => SubmitOrder(getIt()));
  getIt.registerFactory(
    () => CreateOrderCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt()),
  );
}
