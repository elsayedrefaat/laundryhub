import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/rpc_response.dart';
import '../../../../core/supabase/supabase_constants.dart';
import '../models/bag_option_model.dart';
import '../models/pricing_settings_model.dart';
import '../models/service_option_model.dart';
import '../models/special_item_model.dart';

/// Contract for the Create Order flow's catalog reads, promo validation, and
/// order submission.
abstract interface class CreateOrderDatasource {
  Future<List<ServiceOptionModel>> getServiceOptions();

  Future<List<BagOptionModel>> getBagOptions();

  Future<List<SpecialItemModel>> getSpecialItems();

  Future<PricingSettingsModel> getPricingSettings();

  /// Calls the `validate_promo` Edge Function, returning its decoded
  /// `data` payload (`{valid, discount_amount, message, ...}`).
  Future<Map<String, dynamic>> validatePromo({
    required String code,
    String? bagSlug,
    required List<Map<String, dynamic>> specialItems,
  });

  /// Calls the `create_order` Edge Function, returning its decoded `data`
  /// payload (`{order: {...}, items: [...]}`).
  Future<Map<String, dynamic>> submitOrder({
    required String pickupAddressId,
    required String deliveryAddressId,
    required String serviceSlug,
    required String bagSlug,
    required List<Map<String, dynamic>> specialItems,
    required String pickupDate,
    required String pickupPeriod,
    required String deliveryDate,
    required String deliveryPeriod,
    String? promoCode,
  });
}

/// [CreateOrderDatasource] backed by Supabase: direct table reads for the
/// catalog (governed by RLS — any authenticated user reads active rows),
/// and the `validate_promo`/`create_order` Edge Functions for anything that
/// prices or writes an order, since all money is computed server-side.
class SupabaseCreateOrderDatasource implements CreateOrderDatasource {
  SupabaseCreateOrderDatasource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<ServiceOptionModel>> getServiceOptions() async {
    final rows = await _client
        .from(SupabaseConstants.servicesTable)
        .select('slug, icon_key, title, subtitle')
        .eq('is_active', true)
        .order('sort_order');
    return [for (final row in rows) ServiceOptionModel.fromMap(row)];
  }

  @override
  Future<List<BagOptionModel>> getBagOptions() async {
    final rows = await _client
        .from(SupabaseConstants.bagOptionsTable)
        .select('slug, title, subtitle, price, is_most_popular')
        .eq('is_active', true)
        .order('sort_order');
    return [for (final row in rows) BagOptionModel.fromMap(row)];
  }

  @override
  Future<List<SpecialItemModel>> getSpecialItems() async {
    final rows = await _client
        .from(SupabaseConstants.specialItemsTable)
        .select('slug, name, price')
        .eq('is_active', true)
        .order('sort_order');
    return [for (final row in rows) SpecialItemModel.fromMap(row)];
  }

  @override
  Future<PricingSettingsModel> getPricingSettings() async {
    final rows = await _client
        .from(SupabaseConstants.appSettingsTable)
        .select('key, value')
        .inFilter('key', ['shipping_fee', 'tax_rate']);
    final values = {for (final row in rows) row['key'] as String: row['value']};
    return PricingSettingsModel.fromValues(values);
  }

  @override
  Future<Map<String, dynamic>> validatePromo({
    required String code,
    String? bagSlug,
    required List<Map<String, dynamic>> specialItems,
  }) async {
    final response = await _client.functions.invoke(
      SupabaseConstants.fnValidatePromo,
      body: {'code': code, 'bag_slug': bagSlug, 'special_items': specialItems},
    );
    return RpcResponse.dataMap(response.data);
  }

  @override
  Future<Map<String, dynamic>> submitOrder({
    required String pickupAddressId,
    required String deliveryAddressId,
    required String serviceSlug,
    required String bagSlug,
    required List<Map<String, dynamic>> specialItems,
    required String pickupDate,
    required String pickupPeriod,
    required String deliveryDate,
    required String deliveryPeriod,
    String? promoCode,
  }) async {
    final response = await _client.functions.invoke(
      SupabaseConstants.fnCreateOrder,
      body: {
        'pickup_address_id': pickupAddressId,
        'delivery_address_id': deliveryAddressId,
        'service_slug': serviceSlug,
        'bag_slug': bagSlug,
        'special_items': specialItems,
        'pickup_date': pickupDate,
        'pickup_period': pickupPeriod,
        'delivery_date': deliveryDate,
        'delivery_period': deliveryPeriod,
        'promo_code': promoCode,
      },
    );
    return RpcResponse.dataMap(response.data);
  }
}
