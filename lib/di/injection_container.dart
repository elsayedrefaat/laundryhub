import 'package:get_it/get_it.dart';

import 'modules/addresses_module.dart';
import 'modules/auth_module.dart';
import 'modules/core_module.dart';
import 'modules/create_order_module.dart';
import 'modules/home_module.dart';
import 'modules/notifications_module.dart';
import 'modules/orders_module.dart';
import 'modules/profile_module.dart';

final GetIt getIt = GetIt.instance;

/// Registers every dependency with [getIt]. Call once during app bootstrap,
/// before `runApp` — after `Supabase.initialize`, since most registrations
/// resolve a live `SupabaseClient`.
///
/// Registration is split into per-feature modules (`di/modules/*`) so this
/// stays a readable table of contents. Ordering matters where a module's
/// repository depends on another feature's: `get_it` resolves lazily, but the
/// order below documents the intended dependency direction (Profile +
/// Addresses before Home; Addresses before Create Order).
void configureDependencies() {
  registerCoreModule(getIt);
  registerAuthModule(getIt);
  registerProfileModule(getIt);
  registerAddressesModule(getIt);
  registerHomeModule(getIt);
  registerOrdersModule(getIt);
  registerCreateOrderModule(getIt);
  registerNotificationsModule(getIt);
}
