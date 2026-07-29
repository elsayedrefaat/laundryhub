import '../../domain/entities/bag_option.dart';

/// Faithful representation of a `public.bag_options` row.
class BagOptionModel {
  const BagOptionModel({
    required this.slug,
    required this.title,
    this.subtitle,
    required this.price,
    this.isMostPopular = false,
  });

  final String slug;
  final String title;
  final String? subtitle;
  final double price;
  final bool isMostPopular;

  factory BagOptionModel.fromMap(Map<String, dynamic> map) {
    return BagOptionModel(
      slug: map['slug'] as String,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String?,
      price: (map['price'] as num).toDouble(),
      isMostPopular: (map['is_most_popular'] as bool?) ?? false,
    );
  }

  BagOption toBagOption() {
    return BagOption(
      id: slug,
      title: title,
      subtitle: subtitle ?? '',
      price: price,
      isMostPopular: isMostPopular,
    );
  }
}
