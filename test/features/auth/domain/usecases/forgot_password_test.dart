import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:laundry_app/features/auth/domain/usecases/forgot_password.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late ForgotPassword useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = ForgotPassword(repository);
  });

  test(
    'delegates to AuthRepository.forgotPassword with the given email and returns its result',
    () async {
      when(
        () => repository.forgotPassword('user@example.com'),
      ).thenAnswer((_) async => const Right(unit));

      final result = await useCase('user@example.com');

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => repository.forgotPassword('user@example.com')).called(1);
    },
  );

  test('propagates a Failure from the repository unchanged', () async {
    const failure = UnexpectedFailure('No user found with that email.');
    when(() => repository.forgotPassword(any())).thenAnswer((_) async => const Left(failure));

    final result = await useCase('unknown@example.com');

    expect(result, const Left<Failure, Unit>(failure));
  });
}
