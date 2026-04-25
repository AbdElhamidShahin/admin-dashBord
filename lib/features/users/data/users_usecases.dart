import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';
import 'package:admin_dashboard/features/users/data/app_user.dart';
import 'package:admin_dashboard/features/users/data/users_repository.dart';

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
