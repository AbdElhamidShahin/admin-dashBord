import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/users/data/models/app_user.dart';
import 'package:admin_dashboard/features/users/data/repositories/users_repository.dart';
import 'package:admin_dashboard/features/users/data/services/users_service.dart';

class UsersRepositoryImpl implements UsersRepository {
  final UsersService service;
  UsersRepositoryImpl(this.service);

  @override
  Future<Either<Failure, List<AppUser>>> getUsers() async {
    try {
      final users = await service.getUsers();
      return Right(users.map((u) => u.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUser(String id) async {
    try {
      await service.deleteUser(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
