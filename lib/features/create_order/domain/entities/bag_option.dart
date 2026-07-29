import 'package:equatable/equatable.dart';

/// One selectable bag size on the "Bag & Items" step.
class BagOption extends Equatable {
  const BagOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.price,
    this.isMostPopular = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final double price;
  final bool isMostPopular;

  @override
  List<Object?> get props => [id, title, subtitle, price, isMostPopular];
}
