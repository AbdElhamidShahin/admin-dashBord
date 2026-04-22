import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/users_repository.dart';

class GetUsersUseCase extends UseCase<List<AppUser>, NoParams> {
  final UsersRepository repository;
  GetUsersUseCase(this.repository);

  @override
  Future<Either<Failure, List<AppUser>>> call(NoParams params) =>
      repository.getUsers();
}

class DeleteUserUseCase extends UseCase<void, String> {
  final UsersRepository repository;
  DeleteUserUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String id) => repository.deleteUser(id);
}
