import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/features/users/data/app_user_model.dart';

abstract class UsersRemoteDatasource {
  Future<List<AppUserModel>> getUsers();
  Future<void> deleteUser(String id);
}

class UsersRemoteDatasourceImpl implements UsersRemoteDatasource {
  final _client = SupabaseService.client;

  /// Try to fetch from a table, ordering safely
  Future<List<dynamic>> _fetch(String table) async {
    // Try created_at ordering first
    try {
      return await _client.from(table).select().order('created_at', ascending: false);
    } catch (_) {}
    // Fallback: order by id
    try {
      return await _client.from(table).select().order('id', ascending: false);
    } catch (_) {}
    // Last resort: no ordering
    return await _client.from(table).select();
  }

  @override
  Future<List<AppUserModel>> getUsers() async {
    // Try 'users' table first, then 'profiles'
    for (final table in ['users', 'profiles']) {
      try {
        final data = await _fetch(table);
        return (data).map((e) => AppUserModel.fromJson(e as Map<String, dynamic>)).toList();
      } catch (_) {}
    }
    throw Exception('تعذّر تحميل المستخدمين: تأكد من وجود جدول users أو profiles في Supabase');
  }

  @override
  Future<void> deleteUser(String id) async {
    for (final table in ['users', 'profiles']) {
      try {
        await _client.from(table).delete().eq('id', id);
        return;
      } catch (_) {}
    }
  }
}
