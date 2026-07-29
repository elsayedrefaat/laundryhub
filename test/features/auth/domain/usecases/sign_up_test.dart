import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/features/auth/domain/entities/auth_user.dart';
import 'package:laundry_app/features/auth/domain/entities/sign_up_result.dart';
import 'package:laundry_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:laundry_app/features/auth/domain/usecases/sign_up.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignUp useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignUp(repository);
  });

  const user = AuthUser(id: 'user-1', email: 'new@example.com', phone: null);

  test('delegates to AuthRepository.signUp with the given fields and returns its result', () async {
    when(
      () => repository.signUp(
        email: 'new@example.com',
        password: 'password123',
        fullName: 'New User',
        phone: '+1234567890',
      ),
    ).thenAnswer((_) async => const Right(SignUpAuthenticated(user)));

    final result = await useCase(
      const SignUpParams(
        email: 'new@example.com',
        password: 'password123',
        fullName: 'New User',
        phone: '+1234567890',
      ),
    );

    expect(result, const Right<Failure, SignUpResult>(SignUpAuthenticated(user)));
    verify(
      () => repository.signUp(
        email: 'new@example.com',
        password: 'password123',
        fullName: 'New User',
        phone: '+1234567890',
      ),
    ).called(1);
  });

  test(
    'propagates a SignUpConfirmationRequired result unchanged, when email confirmation is required',
    () async {
      when(
        () => repository.signUp(
          email: any(named: 'email'),
          password: any(named: 'password'),
          fullName: any(named: 'fullName'),
          phone: any(named: 'phone'),
        ),
      ).thenAnswer((_) async => const Right(SignUpConfirmationRequired(user)));

      final result = await useCase(
        const SignUpParams(email: 'new@example.com', password: 'password123'),
      );

      expect(result, const Right<Failure, SignUpResult>(SignUpConfirmationRequired(user)));
    },
  );

  test('propagates a Failure from the repository unchanged', () async {
    const failure = UnexpectedFailure('Email already registered.');
    when(
      () => repository.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
        fullName: any(named: 'fullName'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(
      const SignUpParams(email: 'new@example.com', password: 'password123'),
    );

    expect(result, const Left<Failure, SignUpResult>(failure));
  });
}
