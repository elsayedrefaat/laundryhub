import 'package:equatable/equatable.dart';

/// One optional special item on the "Bag & Items" step (e.g. a blanket),
/// with a per-item quantity.
class SpecialItem extends Equatable {
  const SpecialItem({required this.id, required this.name, required this.price, this.quantity = 0});

  final String id;
  final String name;
  final double price;
  final int quantity;

  SpecialItem copyWith({int? quantity}) =>
      SpecialItem(id: id, name: name, price: price, quantity: quantity ?? this.quantity);

  @override
  List<Object?> get props => [id, name, price, quantity];
}
