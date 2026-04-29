import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/features/auth/data/models/admin_user_model.dart';

/// Layer 1 — Direct Supabase calls. No business logic here.
class AuthService {
  final _client = SupabaseService.client;

  Future<AdminUserModel> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user == null) throw const AuthException('Sign in failed');

    final adminCheck = await _client
        .from('admins')
        .select()
        .eq('email', email)
        .maybeSingle();

    if (adminCheck == null) {
      await _client.auth.signOut();
      throw const AuthException('Access denied. Not authorized.');
    }

    return AdminUserModel.fromSupabaseUser(response.user!);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  AdminUserModel? getCurrentUser() {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return AdminUserModel.fromSupabaseUser(user);
  }
}
