import '../../domain/entities/special_item.dart';

/// Faithful representation of a `public.special_items` row.
class SpecialItemModel {
  const SpecialItemModel({required this.slug, required this.name, required this.price});

  final String slug;
  final String name;
  final double price;

  factory SpecialItemModel.fromMap(Map<String, dynamic> map) {
    return SpecialItemModel(
      slug: map['slug'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
    );
  }

  /// Quantity always starts at 0 — the catalog itself carries no per-user
  /// selection, only the Create Order draft does.
  SpecialItem toSpecialItem() => SpecialItem(id: slug, name: name, price: price);
}
