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
    final data = await _client
        .from('users')
        .select()
        .order('created_at', ascending: false);
    return (data as List).map((e) => AppUserModel.fromJson(e)).toList();
  }

  @override
  Future<void> deleteUser(String id) async {
    await _client.from('users').delete().eq('id', id);
  }
}
