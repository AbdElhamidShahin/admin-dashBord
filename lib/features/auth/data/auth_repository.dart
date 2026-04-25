import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/auth/data/admin_user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AdminUser>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> signOut();

  AdminUser? getCurrentUser();
}
