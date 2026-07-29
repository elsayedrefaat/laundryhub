import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/tracked_order.dart';
import '../../domain/usecases/get_order_by_id.dart';
import '../../domain/usecases/get_orders.dart';
import '../../domain/usecases/submit_order_rating.dart';
import 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._getOrders, this._submitOrderRating, this._getOrderById)
    : super(const OrdersInitial());

  final GetOrders _getOrders;
  final SubmitOrderRating _submitOrderRating;
  final GetOrderById _getOrderById;

  Future<void> load() async {
    emit(const OrdersLoading());
    final result = await _getOrders(const NoParams());
    result.match(
      (failure) => emit(OrdersError(failure.message)),
      (data) => emit(OrdersLoaded(data)),
    );
  }

  /// Rates a delivered order. Returns the updated order on success, or
  /// `null` on failure — the Order Detail page decides how to react (e.g.
  /// reverting an optimistic star selection) rather than this Cubit owning
  /// that screen's local state.
  Future<TrackedOrder?> submitRating({required String orderNumber, required int rating}) async {
    final result = await _submitOrderRating(
      SubmitOrderRatingParams(orderNumber: orderNumber, rating: rating),
    );
    return result.match((failure) => null, (order) => order);
  }

  /// Resolves an order by id — used to navigate to a specific order from
  /// somewhere outside this Cubit's own loaded list (e.g. tapping an
  /// order-linked notification). Returns `null` on failure; the caller
  /// decides how to react (e.g. showing an error) rather than this Cubit
  /// owning that screen's state.
  Future<TrackedOrder?> getOrderById(String id) async {
    final result = await _getOrderById(id);
    return result.match((failure) => null, (order) => order);
  }
}
