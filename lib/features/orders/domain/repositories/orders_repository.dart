import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entities/orders_data.dart';
import '../entities/tracked_order.dart';

/// Source of the data the Orders screen displays.
abstract class OrdersRepository {
  Future<Either<Failure, OrdersData>> getOrders();

  /// Rates a delivered order, replacing its previous rating (if any).
  /// Returns the updated order.
  Future<Either<Failure, TrackedOrder>> submitRating({
    required String orderNumber,
    required int rating,
  });

  /// Fetches a single order by its id, regardless of its current status —
  /// used to resolve an order-linked notification's target.
  Future<Either<Failure, TrackedOrder>> getOrderById(String id);
}
