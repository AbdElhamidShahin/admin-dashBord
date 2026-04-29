import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/users/data/models/app_user.dart';

abstract class UsersRepository {
  Future<Either<Failure, List<AppUser>>> getUsers();
  Future<Either<Failure, void>> deleteUser(String id);
}
