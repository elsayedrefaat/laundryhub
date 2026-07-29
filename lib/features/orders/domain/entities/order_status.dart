/// Where a [TrackedOrder] stands in its overall lifecycle — distinct from
/// [OrderTimelineStep]'s per-step status, which only applies while an order
/// is [inTransit].
enum OrderStatus { inTransit, delivered, cancelled }
