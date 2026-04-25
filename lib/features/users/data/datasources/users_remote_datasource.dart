import '../../../../core/services/supabase_service.dart';
import '../models/app_user_model.dart';

abstract class UsersRemoteDatasource {
  Future<List<AppUserModel>> getUsers();
  Future<void> deleteUser(String id);
}

class UsersRemoteDatasourceImpl implements UsersRemoteDatasource {
  final _client = SupabaseService.client;

  @override
  Future<List<AppUserModel>> getUsers() async {
    // Try 'users' first, then fall back to 'profiles'.
    // This handles both common Supabase schema conventions.
    try {
      final data = await _client
          .from('users')
          .select()
          .order('created_at', ascending: false);
      return (data as List).map((e) => AppUserModel.fromJson(e)).toList();
    } on Exception {
      try {
        final data = await _client
            .from('profiles')
            .select()
            .order('created_at', ascending: false);
        return (data as List).map((e) => AppUserModel.fromJson(e)).toList();
      } on Exception catch (e) {
        throw Exception('Could not load users: $e');
      }
    }
  }

  @override
  Future<void> deleteUser(String id) async {
    // Try both table names gracefully
    try {
      await _client.from('users').delete().eq('id', id);
    } on Exception {
      await _client.from('profiles').delete().eq('id', id);
    }
  }
}
