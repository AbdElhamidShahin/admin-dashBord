import 'package:admin_dashboard/features/users/data/users_datasource.dart';
import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/users/data/app_user.dart';
import 'package:admin_dashboard/features/users/data/users_repository.dart';

class UsersRepositoryImpl implements UsersRepository {
  final UsersRemoteDatasource datasource;
  UsersRepositoryImpl(this.datasource);

  @override
  Future<Either<Failure, List<AppUser>>> getUsers() async {
    try {
      final users = await datasource.getUsers();
      return Right(users.map((u) => u.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUser(String id) async {
    try {
      await datasource.deleteUser(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
