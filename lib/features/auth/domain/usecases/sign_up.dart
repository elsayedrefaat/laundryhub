import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/sign_up_result.dart';
import '../repositories/auth_repository.dart';

class SignUpParams extends Equatable {
  const SignUpParams({required this.email, required this.password, this.fullName, this.phone});

  final String email;
  final String password;
  final String? fullName;
  final String? phone;

  @override
  List<Object?> get props => [email, password, fullName, phone];
}

class SignUp implements UseCase<SignUpResult, SignUpParams> {
  const SignUp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, SignUpResult>> call(SignUpParams params) {
    return _repository.signUp(
      email: params.email,
      password: params.password,
      fullName: params.fullName,
      phone: params.phone,
    );
  }
}
