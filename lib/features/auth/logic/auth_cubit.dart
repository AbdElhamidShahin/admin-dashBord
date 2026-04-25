import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/auth/data/sign_in_usecase.dart';
import 'package:admin_dashboard/features/auth/data/sign_out_usecase.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final SignInUseCase signInUseCase;
  final SignOutUseCase signOutUseCase;

  AuthCubit({required this.signInUseCase, required this.signOutUseCase})
      : super(const AuthInitial());

  Future<void> signIn({required String email, required String password}) async {
    emit(const AuthLoading());
    final result = await signInUseCase(SignInParams(email: email, password: password));
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> signOut() async {
    emit(const AuthLoading());
    final result = await signOutUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const AuthUnauthenticated()),
    );
  }
}
