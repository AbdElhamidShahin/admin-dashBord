import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/features/auth/data/admin_user_model.dart';

abstract class AuthRemoteDatasource {
  Future<AdminUserModel> signIn({
    required String email,
    required String password,
  });
  Future<void> signOut();
  AdminUserModel? getCurrentUser();
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final _client = SupabaseService.client;

  @override
  Future<AdminUserModel> signIn({
    required String email,
    required String password,
  }) async {
    // 1. Login بالإيميل وكلمة السر
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user == null) throw const AuthException('Sign in failed');

    // 2. تحقق إنه موجود في جدول admins
    final adminCheck = await _client
        .from('admins')
        .select()
        .eq('email', email)
        .maybeSingle();

    if (adminCheck == null) {
      // إيميله مش في الـ admins list — اطرده
      await _client.auth.signOut();
      throw const AuthException('Access denied. Not authorized.');
    }

    return AdminUserModel.fromSupabaseUser(response.user!);
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  AdminUserModel? getCurrentUser() {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return AdminUserModel.fromSupabaseUser(user);
  }
}