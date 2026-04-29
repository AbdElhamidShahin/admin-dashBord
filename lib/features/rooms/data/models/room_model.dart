import 'dart:convert';
import 'package:admin_dashboard/features/rooms/data/models/room.dart';

class RoomModel extends Room {
  const RoomModel({
    required super.id,
    required super.hotelId,
    required super.name,
    required super.capacity,
    super.bedType,
    super.area,
    super.price,
    super.discountPrice,
    super.vrUrl,
    super.mainImage,
    required super.gallery,
    required super.facilities,
    required super.isAvailable,
    required super.createdAt,
    required super.isDeleted,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    List<String> parseTextArray(dynamic val) {
      if (val == null) return [];
      if (val is List) return val.map((e) => e.toString()).toList();
      if (val is String) {
        try {
          final decoded = jsonDecode(val);
          if (decoded is List) return decoded.map((e) => e.toString()).toList();
        } catch (_) {}
      }
      return [];
    }

    Map<String, dynamic> parseJsonb(dynamic val) {
      if (val == null) return {};
      if (val is Map) return Map<String, dynamic>.from(val);
      if (val is String) {
        try {
          return Map<String, dynamic>.from(jsonDecode(val));
        } catch (_) {}
      }
      return {};
    }

    return RoomModel(
      id: json['id'] as String,
      hotelId: json['hotel_id'] as String,
      name: json['name'] as String,
      capacity: (json['capacity'] as num?)?.toInt() ?? 2,
      bedType: json['bed_type'] as String?,
      area: (json['area'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toDouble(),
      discountPrice: (json['discount_price'] as num?)?.toDouble(),
      vrUrl: json['vr_url'] as String?,
      mainImage: json['main_image'] as String?,
      gallery: parseTextArray(json['gallery']),
      facilities: parseJsonb(json['facilities']),
      isAvailable: json['is_available'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      isDeleted: json['is_deleted'] as bool? ?? false,
    );
  }

  Room toEntity() => Room(
        id: id,
        hotelId: hotelId,
        name: name,
        capacity: capacity,
        bedType: bedType,
        area: area,
        price: price,
        discountPrice: discountPrice,
        vrUrl: vrUrl,
        mainImage: mainImage,
        gallery: gallery,
        facilities: facilities,
        isAvailable: isAvailable,
        createdAt: createdAt,
        isDeleted: isDeleted,
      );
}
