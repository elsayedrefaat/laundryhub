import 'package:bloc_test/bloc_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/auth/domain/entities/auth_user.dart';
import 'package:laundry_app/features/auth/domain/entities/sign_up_result.dart';
import 'package:laundry_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:laundry_app/features/auth/domain/usecases/forgot_password.dart';
import 'package:laundry_app/features/auth/domain/usecases/login.dart';
import 'package:laundry_app/features/auth/domain/usecases/login_as_guest.dart';
import 'package:laundry_app/features/auth/domain/usecases/logout.dart';
import 'package:laundry_app/features/auth/domain/usecases/sign_up.dart';
import 'package:laundry_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:laundry_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:mocktail/mocktail.dart';

class MockSignUp extends Mock implements SignUp {}

class MockLogin extends Mock implements Login {}

class MockLoginAsGuest extends Mock implements LoginAsGuest {}

class MockLogout extends Mock implements Logout {}

class MockForgotPassword extends Mock implements ForgotPassword {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockSignUp signUp;
  late MockLogin login;
  late MockLoginAsGuest loginAsGuest;
  late MockLogout logout;
  late MockForgotPassword forgotPassword;
  late MockAuthRepository repository;

  const user = AuthUser(id: 'user-1', email: 'user@example.com', phone: null);

  AuthCubit buildCubit() =>
      AuthCubit(signUp, login, loginAsGuest, logout, forgotPassword, repository);

  setUpAll(() {
    registerFallbackValue(const SignUpParams(email: '', password: ''));
    registerFallbackValue(const LoginParams(email: '', password: ''));
  });

  setUp(() {
    signUp = MockSignUp();
    login = MockLogin();
    loginAsGuest = MockLoginAsGuest();
    logout = MockLogout();
    forgotPassword = MockForgotPassword();
    repository = MockAuthRepository();

    // Default: no restored session, and no further auth-state events unless
    // an individual test overrides these.
    when(() => repository.getCurrentUser()).thenReturn(null);
    when(() => repository.authStateChanges()).thenAnswer((_) => const Stream.empty());
  });

  group('initial state', () {
    blocTest<AuthCubit, AuthState>(
      'is AuthUnauthenticated when there is no restored session',
      build: buildCubit,
      verify: (cubit) => expect(cubit.state, const AuthUnauthenticated()),
    );

    blocTest<AuthCubit, AuthState>(
      'is AuthAuthenticated when Supabase already restored a session at construction time',
      setUp: () => when(() => repository.getCurrentUser()).thenReturn(user),
      build: buildCubit,
      verify: (cubit) => expect(cubit.state, const AuthAuthenticated(user)),
    );
  });

  blocTest<AuthCubit, AuthState>(
    'signUp emits AuthAuthenticated when Supabase returns a session (email confirmation off)',
    setUp: () =>
        when(() => signUp(any())).thenAnswer((_) async => const Right(SignUpAuthenticated(user))),
    build: buildCubit,
    act: (cubit) => cubit.signUp(email: 'user@example.com', password: 'password123'),
    expect: () => [const AuthAuthenticated(user)],
  );

  test('signUp returns a SignUpAuthenticated result when Supabase returns a session', () async {
    when(() => signUp(any())).thenAnswer((_) async => const Right(SignUpAuthenticated(user)));
    final cubit = buildCubit();

    final result = await cubit.signUp(email: 'user@example.com', password: 'password123');

    expect(result, const Right<Failure, SignUpResult>(SignUpAuthenticated(user)));
    await cubit.close();
  });

  blocTest<AuthCubit, AuthState>(
    'signUp does NOT emit AuthAuthenticated when Supabase requires email confirmation (no session)',
    setUp: () => when(
      () => signUp(any()),
    ).thenAnswer((_) async => const Right(SignUpConfirmationRequired(user))),
    build: buildCubit,
    act: (cubit) => cubit.signUp(email: 'user@example.com', password: 'password123'),
    expect: () => <AuthState>[],
    verify: (cubit) => expect(cubit.state, const AuthUnauthenticated()),
  );

  blocTest<AuthCubit, AuthState>(
    'signUp does not change state and returns the failure on error',
    setUp: () => when(
      () => signUp(any()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('Email already registered.'))),
    build: buildCubit,
    act: (cubit) => cubit.signUp(email: 'taken@example.com', password: 'password123'),
    expect: () => <AuthState>[],
    verify: (cubit) => expect(cubit.state, const AuthUnauthenticated()),
  );

  blocTest<AuthCubit, AuthState>(
    'login emits AuthAuthenticated and returns the signed-in user on success',
    setUp: () => when(() => login(any())).thenAnswer((_) async => const Right(user)),
    build: buildCubit,
    act: (cubit) => cubit.login(email: 'user@example.com', password: 'password123'),
    expect: () => [const AuthAuthenticated(user)],
  );

  blocTest<AuthCubit, AuthState>(
    'login does not change state and returns the failure on error',
    setUp: () => when(
      () => login(any()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('Invalid login credentials.'))),
    build: buildCubit,
    act: (cubit) => cubit.login(email: 'user@example.com', password: 'wrong'),
    expect: () => <AuthState>[],
    verify: (cubit) => expect(cubit.state, const AuthUnauthenticated()),
  );

  blocTest<AuthCubit, AuthState>(
    'logout emits AuthUnauthenticated after a signed-in session',
    setUp: () {
      when(() => repository.getCurrentUser()).thenReturn(user);
      when(() => logout(const NoParams())).thenAnswer((_) async => const Right(unit));
    },
    build: buildCubit,
    act: (cubit) => cubit.logout(),
    expect: () => [const AuthUnauthenticated()],
  );

  blocTest<AuthCubit, AuthState>(
    'forgotPassword does not change auth state',
    setUp: () => when(() => forgotPassword(any())).thenAnswer((_) async => const Right(unit)),
    build: buildCubit,
    act: (cubit) => cubit.forgotPassword('user@example.com'),
    expect: () => <AuthState>[],
  );

  test('forgotPassword returns the use case result', () async {
    when(() => forgotPassword(any())).thenAnswer((_) async => const Right(unit));
    final cubit = buildCubit();

    final result = await cubit.forgotPassword('user@example.com');

    expect(result, const Right<Failure, Unit>(unit));
    await cubit.close();
  });
}
