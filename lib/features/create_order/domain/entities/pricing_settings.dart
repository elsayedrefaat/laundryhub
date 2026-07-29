import 'package:equatable/equatable.dart';

/// Server-owned pricing configuration (from `app_settings`) used to compute
/// the Review step's estimated total. Purely a client-side estimate — the
/// `create_order` RPC recomputes shipping/tax authoritatively and ignores
/// whatever the client sends.
class PricingSettings extends Equatable {
  const PricingSettings({required this.shipping, required this.taxRate});

  final double shipping;
  final double taxRate;

  @override
  List<Object?> get props => [shipping, taxRate];
}
