import '../../domain/entities/booking.dart';

class BookingModel extends Booking {
  const BookingModel({
    required super.id,
    required super.userId,
    required super.hotelName,
    required super.roomId,
    required super.checkIn,
    required super.checkOut,
    required super.totalAmount,
    required super.status,
    required super.paymentStatus,
    super.paymentMethod,
    required super.createdAt,
    super.userName,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? '',
      hotelName: json['hotel_name'] as String? ?? 'Unknown Hotel',
      roomId: json['room_id'] as String? ?? '',
      checkIn: json['check_in'] != null
          ? DateTime.parse(json['check_in'] as String)
          : DateTime.now(),
      checkOut: json['check_out'] != null
          ? DateTime.parse(json['check_out'] as String)
          : DateTime.now(),
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'pending',
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      paymentMethod: json['payment_method'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Booking toEntity() => Booking(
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
        userName: userName,
      );
}
