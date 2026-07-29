/// Central place for the string identifiers used against the backend (table
/// names, RPC/Edge Function names, storage buckets). Keeping these here avoids
/// raw string literals scattered across data sources and repositories.
///
/// Environment values (SUPABASE_URL / SUPABASE_ANON_KEY) live in
/// `lib/core/config/env.dart` — read them through [Env], not here.
abstract final class SupabaseConstants {
  // --- Tables ---
  static const String profilesTable = 'profiles';
  static const String addressesTable = 'addresses';
  static const String serviceCategoriesTable = 'service_categories';
  static const String servicesTable = 'services';
  static const String bagOptionsTable = 'bag_options';
  static const String specialItemsTable = 'special_items';
  static const String ordersTable = 'orders';
  static const String orderItemsTable = 'order_items';
  static const String orderStatusEventsTable = 'order_status_events';
  static const String orderRatingsTable = 'order_ratings';
  static const String promoCodesTable = 'promo_codes';
  static const String notificationsTable = 'notifications';
  static const String bannersTable = 'banners';
  static const String appSettingsTable = 'app_settings';

  // --- Edge Functions / RPCs (Phase 4 backend) ---
  static const String fnCreateOrder = 'create_order';
  static const String fnValidatePromo = 'validate_promo';
  static const String fnAssignEmployee = 'assign_employee';
  static const String fnUpdateOrderStatus = 'update_order_status';
  static const String fnCompleteOrder = 'complete_order';
  static const String fnSubmitOrderRating = 'submit_order_rating';
  static const String fnSendNotification = 'send_notification';
  static const String fnUpdateAppSettings = 'update_app_settings';

  // --- Storage buckets ---
  static const String avatarsBucket = 'avatars';
  static const String bannersBucket = 'banners';
  static const String serviceIconsBucket = 'service-icons';
}
