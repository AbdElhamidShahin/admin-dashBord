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
      id: (json['id'] as String?) ?? '',
      userId: (json['user_id'] as String?) ?? '',
      hotelName: (json['hotel_name'] as String?) ?? 'Unknown Hotel',
      roomId: (json['room_id'] as String?) ?? '—',
      checkIn: _parseDate(json['check_in']),
      checkOut: _parseDate(json['check_out']),
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      // Normalise status: anything not recognised defaults to 'pending'
      status: _normaliseStatus(json['status']),
      // Normalise payment: 'unpaid' → 'pending', anything not 'paid' → 'pending'
      paymentStatus: _normalisePayment(json['payment_status']),
      paymentMethod: json['payment_method'] as String?,
      createdAt: _parseDate(json['created_at']),
    );
  }

  /// Variant that accepts a pre-resolved user name from a join.
  factory BookingModel.fromJsonWithName(
    Map<String, dynamic> json,
    String? resolvedName,
  ) {
    final base = BookingModel.fromJson(json);
    return BookingModel(
      id: base.id,
      userId: base.userId,
      hotelName: base.hotelName,
      roomId: base.roomId,
      checkIn: base.checkIn,
      checkOut: base.checkOut,
      totalAmount: base.totalAmount,
      status: base.status,
      paymentStatus: base.paymentStatus,
      paymentMethod: base.paymentMethod,
      createdAt: base.createdAt,
      userName: resolvedName ?? base.userName,
    );
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    try {
      return DateTime.parse(value as String);
    } catch (_) {
      return DateTime.now();
    }
  }

  static String _normaliseStatus(dynamic raw) {
    final s = (raw as String?)?.toLowerCase().trim() ?? 'pending';
    const valid = {'confirmed', 'cancelled', 'pending'};
    return valid.contains(s) ? s : 'pending';
  }

  static String _normalisePayment(dynamic raw) {
    final s = (raw as String?)?.toLowerCase().trim() ?? 'pending';
    if (s == 'paid') return 'paid';
    // 'unpaid', 'failed', unknown → 'pending'
    return 'pending';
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
