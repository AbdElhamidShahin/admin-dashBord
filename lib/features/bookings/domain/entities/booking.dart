import 'package:equatable/equatable.dart';

class Booking extends Equatable {
  final String id;
  final String userId;
  final String hotelName;
  final String roomId;
  final DateTime checkIn;
  final DateTime checkOut;
  final double totalAmount;
  final String status; // confirmed | cancelled | pending
  final String paymentStatus; // paid | pending
  final String? paymentMethod;
  final DateTime createdAt;
  // Relational field — resolved from users table
  final String? userName;

  const Booking({
    required this.id,
    required this.userId,
    required this.hotelName,
    required this.roomId,
    required this.checkIn,
    required this.checkOut,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    required this.createdAt,
    this.userName,
  });

  Booking copyWith({String? userName}) => Booking(
        id: id,
        userId: userId,
        hotelName: hotelName,
        roomId: roomId,
        checkIn: checkIn,
        checkOut: checkOut,
        totalAmount: totalAmount,
        status: status,
        paymentStatus: paymentStatus,
        paymentMethod: paymentMethod,
        createdAt: createdAt,
        userName: userName ?? this.userName,
      );

  @override
  List<Object?> get props => [id, userId, status, paymentStatus];
}
