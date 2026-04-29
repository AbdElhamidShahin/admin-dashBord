import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/auth/data/models/admin_user.dart';

/// Layer 2 — Contract. Cubit depends on this, not on the impl.
abstract class AuthRepository {
  Future<Either<Failure, AdminUser>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> signOut();

  AdminUser? getCurrentUser();
}
