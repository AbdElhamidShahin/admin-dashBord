import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:admin_dashboard/features/auth/data/admin_user.dart';

class AdminUserModel extends AdminUser {
  const AdminUserModel({required super.id, required super.email});

  factory AdminUserModel.fromSupabaseUser(User user) {
    return AdminUserModel(id: user.id, email: user.email ?? '');
  }

  AdminUser toEntity() => AdminUser(id: id, email: email);
}
