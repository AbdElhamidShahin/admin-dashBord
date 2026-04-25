import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/auth/data/admin_user.dart';
import 'package:admin_dashboard/features/auth/data/auth_repository.dart';

import 'auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource datasource;
  AuthRepositoryImpl(this.datasource);

  @override
  Future<Either<Failure, AdminUser>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final user = await datasource.signIn(email: email, password: password);
      return Right(user.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await datasource.signOut();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  AdminUser? getCurrentUser() => datasource.getCurrentUser()?.toEntity();
}
