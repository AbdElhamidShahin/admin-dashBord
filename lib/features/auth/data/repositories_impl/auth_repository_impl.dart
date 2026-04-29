import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/auth/data/models/admin_user.dart';
import 'package:admin_dashboard/features/auth/data/repositories/auth_repository.dart';
import 'package:admin_dashboard/features/auth/data/services/auth_service.dart';

/// Layer 3 — Concrete impl. Uses Service directly.
class AuthRepositoryImpl implements AuthRepository {
  final AuthService service;
  AuthRepositoryImpl(this.service);

  @override
  Future<Either<Failure, AdminUser>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final model = await service.signIn(email: email, password: password);
      return Right(model.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await service.signOut();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  AdminUser? getCurrentUser() => service.getCurrentUser()?.toEntity();
}
