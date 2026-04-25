import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final double walletBalance;
  final String role; // 'admin' | 'viewer'
  final String? stripeCustomerId;
  final DateTime? createdAt;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.walletBalance,
    required this.role,
    this.stripeCustomerId,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, email, role];
}
