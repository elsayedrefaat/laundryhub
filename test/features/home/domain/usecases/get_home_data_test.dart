import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/home/domain/entities/home_data.dart';
import 'package:laundry_app/features/home/domain/entities/pickup_location.dart';
import 'package:laundry_app/features/home/domain/repositories/home_repository.dart';
import 'package:laundry_app/features/home/domain/usecases/get_home_data.dart';
import 'package:mocktail/mocktail.dart';

class MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late MockHomeRepository repository;
  late GetHomeData useCase;

  setUp(() {
    repository = MockHomeRepository();
    useCase = GetHomeData(repository);
  });

  const homeData = HomeData(
    userName: 'sado',
    pickupLocation: PickupLocation(label: 'Work'),
    activeOrder: null,
    quickReorderItems: [],
  );

  test('delegates to HomeRepository.getHomeData and returns its result', () async {
    when(() => repository.getHomeData()).thenAnswer((_) async => const Right(homeData));

    final result = await useCase(const NoParams());

    expect(result, const Right<Failure, HomeData>(homeData));
    verify(() => repository.getHomeData()).called(1);
  });

  test('propagates a Failure from the repository unchanged', () async {
    const failure = UnexpectedFailure();
    when(() => repository.getHomeData()).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const NoParams());

    expect(result, const Left<Failure, HomeData>(failure));
  });
}
