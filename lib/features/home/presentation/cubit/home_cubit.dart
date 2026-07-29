import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/pickup_location.dart';
import '../../domain/usecases/get_home_data.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getHomeData) : super(const HomeInitial());

  final GetHomeData _getHomeData;

  Future<void> load() async {
    emit(const HomeLoading());
    final result = await _getHomeData(const NoParams());
    result.match((failure) => emit(HomeError(failure.message)), (data) => emit(HomeLoaded(data)));
  }

  /// Updates the pickup-location card in place after the user picks a saved
  /// address from [PickupLocationSheet] — a local UI selection, not a
  /// backend call, so there's nothing to await here.
  void selectPickupLocation(String label) {
    final current = state;
    if (current is! HomeLoaded) return;
    emit(HomeLoaded(current.data.copyWith(pickupLocation: PickupLocation(label: label))));
  }
}
