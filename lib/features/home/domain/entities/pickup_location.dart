import 'package:equatable/equatable.dart';

/// A saved pickup address, as shown in the Home screen's location selector.
class PickupLocation extends Equatable {
  const PickupLocation({required this.label});

  /// Short display name, e.g. "Work", "Home".
  final String label;

  @override
  List<Object?> get props => [label];
}
