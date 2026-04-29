import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/auth/data/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Layer 4 — Business logic. Calls Repository directly.
/// ✅ No UseCases — they added zero value here.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit(this.repository) : super(const AuthInitial());

  Future<void> signIn({required String email, required String password}) async {
    emit(const AuthLoading());
    final result = await repository.signIn(email: email, password: password);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> signOut() async {
    emit(const AuthLoading());
    final result = await repository.signOut();
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const AuthUnauthenticated()),
    );
  }
}
