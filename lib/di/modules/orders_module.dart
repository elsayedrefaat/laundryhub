import 'package:get_it/get_it.dart';

import '../../features/orders/data/datasources/orders_datasource.dart';
import '../../features/orders/data/repositories/supabase_orders_repository.dart';
import '../../features/orders/domain/repositories/orders_repository.dart';
import '../../features/orders/domain/usecases/get_order_by_id.dart';
import '../../features/orders/domain/usecases/get_orders.dart';
import '../../features/orders/domain/usecases/submit_order_rating.dart';
import '../../features/orders/presentation/cubit/orders_cubit.dart';

/// Orders feature registrations.
void registerOrdersModule(GetIt getIt) {
  getIt.registerLazySingleton<OrdersDatasource>(() => SupabaseOrdersDatasource(getIt()));
  getIt.registerLazySingleton<OrdersRepository>(() => SupabaseOrdersRepository(getIt(), getIt()));
  getIt.registerLazySingleton(() => GetOrders(getIt()));
  getIt.registerLazySingleton(() => SubmitOrderRating(getIt()));
  getIt.registerLazySingleton(() => GetOrderById(getIt()));
  getIt.registerFactory(() => OrdersCubit(getIt(), getIt(), getIt()));
}
