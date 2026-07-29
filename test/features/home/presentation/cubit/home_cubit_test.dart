import 'package:bloc_test/bloc_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/home/domain/entities/home_data.dart';
import 'package:laundry_app/features/home/domain/entities/pickup_location.dart';
import 'package:laundry_app/features/home/domain/usecases/get_home_data.dart';
import 'package:laundry_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:laundry_app/features/home/presentation/cubit/home_state.dart';
import 'package:mocktail/mocktail.dart';

class MockGetHomeData extends Mock implements GetHomeData {}

void main() {
  late MockGetHomeData getHomeData;

  const homeData = HomeData(
    userName: 'sado',
    pickupLocation: PickupLocation(label: 'Work'),
    activeOrder: null,
    quickReorderItems: [],
  );

  setUp(() {
    getHomeData = MockGetHomeData();
  });

  blocTest<HomeCubit, HomeState>(
    'emits [Loading, Loaded] when the use case succeeds',
    setUp: () =>
        when(() => getHomeData(const NoParams())).thenAnswer((_) async => const Right(homeData)),
    build: () => HomeCubit(getHomeData),
    act: (cubit) => cubit.load(),
    expect: () => [const HomeLoading(), const HomeLoaded(homeData)],
  );

  blocTest<HomeCubit, HomeState>(
    'emits [Loading, Error] when the use case fails',
    setUp: () => when(
      () => getHomeData(const NoParams()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('offline'))),
    build: () => HomeCubit(getHomeData),
    act: (cubit) => cubit.load(),
    expect: () => [const HomeLoading(), const HomeError('offline')],
  );
}
