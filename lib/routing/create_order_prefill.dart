/// Carried via a [GoRouterState.extra] when a flow enters the Create Order
/// steps with some choices already made — e.g. Home's Quick Reorder cards,
/// which jump straight to step 2 with the past order's service, bag, and
/// special items pre-selected.
///
/// Lives in the routing layer, not either feature, so Home and Create Order
/// stay free of a direct dependency on one another.
class CreateOrderPrefill {
  const CreateOrderPrefill({
    required this.serviceId,
    required this.bagId,
    this.specialItemQuantities = const {},
  });

  final String serviceId;
  final String bagId;
  final Map<String, int> specialItemQuantities;
}
