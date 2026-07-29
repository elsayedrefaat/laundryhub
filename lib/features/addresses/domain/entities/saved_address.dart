import 'package:equatable/equatable.dart';

/// One of the user's saved pickup/delivery addresses.
class SavedAddress extends Equatable {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.streetAddress,
    required this.city,
    this.isDefault = false,
  });

  final String id;

  /// A short, user-chosen name for this address (e.g. "Work", "Home").
  final String label;

  final String streetAddress;
  final String city;

  /// Whether this is the address used by default when none is explicitly
  /// chosen. At most one saved address should be default at a time.
  final bool isDefault;

  /// The list row's subtitle line, e.g. "Ave, 138 Albania, Fes Medina, 30000".
  String get formattedAddress => '$streetAddress, $city';

  SavedAddress copyWith({String? label, String? streetAddress, String? city, bool? isDefault}) {
    return SavedAddress(
      id: id,
      label: label ?? this.label,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props => [id, label, streetAddress, city, isDefault];
}
