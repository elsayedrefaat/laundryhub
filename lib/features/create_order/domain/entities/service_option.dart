import 'package:equatable/equatable.dart';

/// Which service illustration represents a [ServiceOption]. Kept separate
/// from Home's `ServiceIconType` — a small duplication is preferable to a
/// cross-feature domain dependency between Home and Create Order.
enum ServiceIconType { washAndIron, ironOnly, dryClean, specialCare }

/// One selectable service offering on the "Select Service" step.
class ServiceOption extends Equatable {
  const ServiceOption({
    required this.id,
    required this.iconType,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final ServiceIconType iconType;
  final String title;
  final String subtitle;

  @override
  List<Object?> get props => [id, iconType, title, subtitle];
}
