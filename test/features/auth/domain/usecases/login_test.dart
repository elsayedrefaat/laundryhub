import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/features/auth/domain/entities/auth_user.dart';
import 'package:laundry_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:laundry_app/features/auth/domain/usecases/login.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late Login useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = Login(repository);
  });

  const user = AuthUser(id: 'user-1', email: 'user@example.com', phone: null);

  test(
    'delegates to AuthRepository.login with the given credentials and returns its result',
    () async {
      when(
        () => repository.login(email: 'user@example.com', password: 'password123'),
      ).thenAnswer((_) async => const Right(user));

      final result = await useCase(
        const LoginParams(email: 'user@example.com', password: 'password123'),
      );

      expect(result, const Right<Failure, AuthUser>(user));
      verify(() => repository.login(email: 'user@example.com', password: 'password123')).called(1);
    },
  );

  test('propagates a Failure from the repository unchanged', () async {
    const failure = UnexpectedFailure('Invalid login credentials.');
    when(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const LoginParams(email: 'user@example.com', password: 'wrong'));

    expect(result, const Left<Failure, AuthUser>(failure));
  });
}
