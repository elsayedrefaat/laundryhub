import '../../domain/entities/pricing_settings.dart';

/// Built from the `shipping_fee` / `tax_rate` rows of `public.app_settings`
/// — a generic key/value table, so there's no single row to map from.
class PricingSettingsModel {
  const PricingSettingsModel({required this.shipping, required this.taxRate});

  final double shipping;
  final double taxRate;

  /// [values] maps each fetched `app_settings.key` to its already-decoded
  /// jsonb `value` (e.g. `{'shipping_fee': 30, 'tax_rate': 0.14}`). A
  /// missing key falls back to [PricingSettings]'s own defaults, so a
  /// project that hasn't configured it yet still shows a sane estimate
  /// instead of failing the whole Create Order flow.
  factory PricingSettingsModel.fromValues(Map<String, dynamic> values) {
    return PricingSettingsModel(
      shipping: (values['shipping_fee'] as num?)?.toDouble() ?? 10,
      taxRate: (values['tax_rate'] as num?)?.toDouble() ?? 0.08,
    );
  }

  PricingSettings toPricingSettings() => PricingSettings(shipping: shipping, taxRate: taxRate);
}
