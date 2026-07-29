import '../../domain/entities/saved_address.dart';

/// Faithful representation of a `public.addresses` row.
class AddressModel {
  const AddressModel({
    required this.id,
    required this.label,
    required this.streetAddress,
    required this.city,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String streetAddress;
  final String city;
  final bool isDefault;

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] as String,
      label: map['label'] as String,
      streetAddress: map['street_address'] as String,
      city: map['city'] as String,
      isDefault: (map['is_default'] as bool?) ?? false,
    );
  }

  SavedAddress toSavedAddress() {
    return SavedAddress(
      id: id,
      label: label,
      streetAddress: streetAddress,
      city: city,
      isDefault: isDefault,
    );
  }
}
