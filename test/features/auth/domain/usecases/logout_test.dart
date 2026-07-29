import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:laundry_app/features/auth/domain/usecases/logout.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late Logout useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = Logout(repository);
  });

  test('delegates to AuthRepository.logout and returns its result', () async {
    when(() => repository.logout()).thenAnswer((_) async => const Right(unit));

    final result = await useCase(const NoParams());

    expect(result, const Right<Failure, Unit>(unit));
    verify(() => repository.logout()).called(1);
  });

  test('propagates a Failure from the repository unchanged', () async {
    const failure = UnexpectedFailure();
    when(() => repository.logout()).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const NoParams());

    expect(result, const Left<Failure, Unit>(failure));
  });
}
