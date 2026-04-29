import 'package:admin_dashboard/features/users/data/models/app_user.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.walletBalance,
    required super.role,
    super.stripeCustomerId,
    super.createdAt,
  });

  factory AppUserModel.fromJson(Map<String, dynamic> j) {
    // Full name: support multiple column names
    final fullName = _s(j, ['full_name', 'fullName', 'name', 'display_name', 'displayName', 'username'])
        ?? _combineName(j)
        ?? _nameFromEmail(j['email']?.toString())
        ?? 'مستخدم غير معروف';

    // Balance: optional – defaults to 0 if missing
    final balance = _num(j, ['wallet_balance', 'walletBalance', 'balance', 'credits']) ?? 0.0;

    // Role: optional – defaults to viewer
    final rawRole = _s(j, ['role', 'user_role', 'userRole', 'type']) ?? '';
    final role = rawRole.toLowerCase() == 'admin' ? 'admin' : 'viewer';

    // created_at: optional – do NOT crash if missing
    DateTime? createdAt;
    final rawDate = j['created_at'] ?? j['createdAt'] ?? j['joined_at'];
    if (rawDate != null) {
      try { createdAt = DateTime.parse(rawDate.toString()); } catch (_) {}
    }

    return AppUserModel(
      id: j['id']?.toString() ?? '',
      fullName: fullName.trim().isNotEmpty ? fullName.trim() : 'مستخدم غير معروف',
      email: j['email']?.toString() ?? '',
      walletBalance: balance,
      role: role,
      stripeCustomerId: j['stripe_customer_id']?.toString() ?? j['stripeCustomerId']?.toString(),
      createdAt: createdAt,
    );
  }

  AppUser toEntity() => AppUser(
        id: id, fullName: fullName, email: email,
        walletBalance: walletBalance, role: role,
        stripeCustomerId: stripeCustomerId, createdAt: createdAt,
      );

  // ─── Helpers ────────────────────────────────────────────────────────────────
  static String? _s(Map j, List<String> keys) {
    for (final k in keys) {
      final v = j[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  static double? _num(Map j, List<String> keys) {
    for (final k in keys) {
      final v = j[k];
      if (v is num) return v.toDouble();
      if (v is String) { final p = double.tryParse(v); if (p != null) return p; }
    }
    return null;
  }

  static String? _combineName(Map j) {
    final first = j['first_name']?.toString().trim() ?? '';
    final last  = j['last_name']?.toString().trim()  ?? '';
    if (first.isEmpty && last.isEmpty) return null;
    return '$first $last'.trim();
  }

  static String? _nameFromEmail(String? email) {
    if (email == null || !email.contains('@')) return null;
    return email.split('@').first.replaceAll(RegExp(r'[._]'), ' ');
  }
}
