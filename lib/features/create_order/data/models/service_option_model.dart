import '../../domain/entities/service_option.dart';

/// Faithful representation of a `public.services` row.
class ServiceOptionModel {
  const ServiceOptionModel({
    required this.slug,
    required this.iconKey,
    required this.title,
    this.subtitle,
  });

  final String slug;
  final String? iconKey;
  final String title;
  final String? subtitle;

  factory ServiceOptionModel.fromMap(Map<String, dynamic> map) {
    return ServiceOptionModel(
      slug: map['slug'] as String,
      iconKey: map['icon_key'] as String?,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String?,
    );
  }

  ServiceOption toServiceOption() {
    return ServiceOption(
      id: slug,
      iconType: _iconTypeFor(iconKey),
      title: title,
      subtitle: subtitle ?? '',
    );
  }

  /// Falls back to [ServiceIconType.washAndIron] for an unknown/missing
  /// `icon_key` rather than throwing — a new catalog entry shouldn't be
  /// able to crash the Select Service screen for everyone.
  static ServiceIconType _iconTypeFor(String? iconKey) => switch (iconKey) {
    'iron_only' => ServiceIconType.ironOnly,
    'dry_clean' => ServiceIconType.dryClean,
    'special_care' => ServiceIconType.specialCare,
    _ => ServiceIconType.washAndIron,
  };
}
