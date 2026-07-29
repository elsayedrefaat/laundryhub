import 'package:equatable/equatable.dart';

/// One priced line in an order's "Service Details" breakdown, e.g.
/// "Medium Bag — Wash & Fold" at $25.
class OrderLineItem extends Equatable {
  const OrderLineItem({required this.label, required this.price});

  final String label;
  final double price;

  @override
  List<Object?> get props => [label, price];
}
