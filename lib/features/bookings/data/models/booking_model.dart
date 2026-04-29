class BookingModel {
  final String id;
  final String userId; // رجعناه عشان الـ Repository والـ UI
  final String roomId; // رجعناه عشان الـ UI
  final String hotelName;
  final String roomName;
  final String userName;
  final String userEmail;
  final double totalAmount;
  final String status;
  final String paymentStatus;
  final String? paymentMethod;
  final DateTime checkIn;
  final DateTime checkOut;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.roomId,
    required this.hotelName,
    required this.roomName,
    required this.userName,
    required this.userEmail,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    required this.checkIn,
    required this.checkOut,
    required this.createdAt,
  });

  // ميثود الـ copyWith عشان الـ Repository يعرف يعدل على الأوبجكت
  BookingModel copyWith({
    String? userName,
    String? userEmail,
  }) {
    return BookingModel(
      id: id,
      userId: userId,
      roomId: roomId,
      hotelName: hotelName,
      roomName: roomName,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      totalAmount: totalAmount,
      status: status,
      paymentStatus: paymentStatus,
      paymentMethod: paymentMethod,
      checkIn: checkIn,
      checkOut: checkOut,
      createdAt: createdAt,
    );
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] is List ? (json['profiles'] as List).first : json['profiles'];
    final room = json['rooms'] is List ? (json['rooms'] as List).first : json['rooms'];
    final hotel = room?['hotels'] is List ? (room?['hotels'] as List).first : room?['hotels'];

    return BookingModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '', // قراءة الـ ID
      roomId: json['room_id']?.toString() ?? '', // قراءة الـ ID
      hotelName: hotel?['name']?.toString() ?? json['hotel_name'] ?? 'غير معروف',
      roomName: room?['name']?.toString() ?? 'غرفة #${json['room_id']?.toString().substring(0, 4) ?? ''}',
      userName: profile?['full_name']?.toString() ?? 'مستخدم مجهول',
      userEmail: profile?['email']?.toString() ?? 'لا يوجد إيميل',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? 'pending',
      paymentStatus: json['payment_status']?.toString() ?? 'pending',
      paymentMethod: json['payment_method']?.toString(),
      checkIn: DateTime.tryParse(json['check_in'] ?? '') ?? DateTime.now(),
      checkOut: DateTime.tryParse(json['check_out'] ?? '') ?? DateTime.now(),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}