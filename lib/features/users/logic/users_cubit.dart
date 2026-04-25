import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/users/data/app_user.dart';
import 'package:admin_dashboard/features/users/data/users_usecases.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class UsersState extends Equatable {
  const UsersState();
  @override
  List<Object?> get props => [];
}

class UsersInitial extends UsersState {
  const UsersInitial();
}

class UsersLoading extends UsersState {
  const UsersLoading();
}

class UsersLoaded extends UsersState {
  final List<AppUser> users;
  const UsersLoaded(this.users);
  @override
  List<Object> get props => [users];
}

class UsersError extends UsersState {
  final String message;
  const UsersError(this.message);
  @override
  List<Object> get props => [message];
}

class UserActionLoading extends UsersState {
  final List<AppUser> users;
  const UserActionLoading(this.users);
  @override
  List<Object> get props => [users];
}

class UserActionSuccess extends UsersState {
  final List<AppUser> users;
  final String message;
  const UserActionSuccess(this.users, this.message);
  @override
  List<Object> get props => [users, message];
}

class UserActionError extends UsersState {
  final List<AppUser> users;
  final String message;
  const UserActionError(this.users, this.message);
  @override
  List<Object> get props => [users, message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class UsersCubit extends Cubit<UsersState> {
  final GetUsersUseCase getUsersUseCase;
  final DeleteUserUseCase deleteUserUseCase;

  UsersCubit({
    required this.getUsersUseCase,
    required this.deleteUserUseCase,
  }) : super(const UsersInitial());

  List<AppUser> get _current {
    final s = state;
    if (s is UsersLoaded) return s.users;
    if (s is UserActionLoading) return s.users;
    if (s is UserActionSuccess) return s.users;
    if (s is UserActionError) return s.users;
    return [];
  }

  Future<void> loadUsers() async {
    emit(const UsersLoading());
    final result = await getUsersUseCase(const NoParams());
    result.fold(
      (f) => emit(UsersError(f.message)),
      (users) => emit(UsersLoaded(users)),
    );
  }

  Future<void> deleteUser(String id) async {
    final users = List<AppUser>.from(_current);
    emit(UserActionLoading(users));
    final result = await deleteUserUseCase(id);
    result.fold(
      (f) => emit(UserActionError(users, f.message)),
      (_) {
        final updated = users.where((u) => u.id != id).toList();
        emit(UserActionSuccess(updated, 'User deleted'));
      },
    );
  }
}
