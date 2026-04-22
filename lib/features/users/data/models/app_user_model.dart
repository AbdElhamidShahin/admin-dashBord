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
    return AppUserModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? 'Unknown',
      email: json['email'] as String? ?? '',
      walletBalance: (json['wallet_balance'] as num?)?.toDouble() ?? 0.0,
      role: json['role'] as String? ?? 'viewer',
      stripeCustomerId: json['stripe_customer_id'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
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
