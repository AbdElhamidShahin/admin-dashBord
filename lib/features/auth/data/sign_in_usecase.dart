import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';
import 'package:admin_dashboard/features/auth/data/admin_user.dart';
import 'package:admin_dashboard/features/auth/data/auth_repository.dart';

class SignInUseCase extends UseCase<AdminUser, SignInParams> {
  final AuthRepository repository;
  SignInUseCase(this.repository);

  @override
  Future<Either<Failure, AdminUser>> call(SignInParams params) {
    return repository.signIn(email: params.email, password: params.password);
  }
}

class SignInParams extends Equatable {
  final String email;
  final String password;

  const SignInParams({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}
