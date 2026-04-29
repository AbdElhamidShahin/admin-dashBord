import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/features/users/data/models/app_user_model.dart';

class UsersService {
  final _client = SupabaseService.client;

  Future<List<dynamic>> _fetch(String table) async {
    try {
      return await _client
          .from(table)
          .select()
          .order('created_at', ascending: false);
    } catch (_) {}
    try {
      return await _client
          .from(table)
          .select()
          .order('id', ascending: false);
    } catch (_) {}
    return await _client.from(table).select();
  }

  Future<List<AppUserModel>> getUsers() async {
    for (final table in ['users', 'profiles']) {
      try {
        final data = await _fetch(table);
        return data
            .map((e) => AppUserModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    throw Exception(
        'تعذّر تحميل المستخدمين: تأكد من وجود جدول users أو profiles في Supabase');
  }

  Future<void> deleteUser(String id) async {
    for (final table in ['users', 'profiles']) {
      try {
        await _client.from(table).delete().eq('id', id);
        return;
      } catch (_) {}
    }
  }
}
