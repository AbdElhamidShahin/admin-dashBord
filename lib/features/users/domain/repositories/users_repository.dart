import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../entities/app_user.dart';

abstract class UsersRepository {
  Future<Either<Failure, List<AppUser>>> getUsers();
  Future<Either<Failure, void>> deleteUser(String id);
}
