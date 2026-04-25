import '../../domain/entities/app_user.dart';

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

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    // Support both 'full_name' and 'name' column conventions
    final fullName = (json['full_name'] as String?)?.trim() ??
        (json['name'] as String?)?.trim() ??
        (json['display_name'] as String?)?.trim() ??
        'Unknown User';

    // Support both 'wallet_balance' and 'balance'
    final balance = (json['wallet_balance'] as num?)?.toDouble() ??
        (json['balance'] as num?)?.toDouble() ??
        0.0;

    // Support 'role' with safe fallback
    final role = ((json['role'] as String?)?.toLowerCase().trim() ?? 'viewer');
    final normRole = (role == 'admin') ? 'admin' : 'viewer';

    DateTime? createdAt;
    final rawCreated = json['created_at'];
    if (rawCreated != null) {
      try {
        createdAt = DateTime.parse(rawCreated as String);
      } catch (_) {
        createdAt = null;
      }
    }

    return AppUserModel(
      id: (json['id'] as String?) ?? '',
      fullName: fullName.isNotEmpty ? fullName : 'Unknown User',
      email: (json['email'] as String?) ?? '',
      walletBalance: balance,
      role: normRole,
      stripeCustomerId: json['stripe_customer_id'] as String?,
      createdAt: createdAt,
    );
  }

  AppUser toEntity() => AppUser(
        id: id,
        fullName: fullName,
        email: email,
        walletBalance: walletBalance,
        role: role,
        stripeCustomerId: stripeCustomerId,
        createdAt: createdAt,
      );
}
