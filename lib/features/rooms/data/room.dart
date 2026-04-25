import 'package:equatable/equatable.dart';

class Room extends Equatable {
  final String id;
  final String hotelId;
  final String name;
  final int capacity;
  final String? bedType;
  final int? area;
  final double? price;
  final double? discountPrice;
  final String? vrUrl;
  final String? mainImage;
  final List<String> gallery;
  final Map<String, dynamic> facilities;
  final bool isAvailable;
  final DateTime createdAt;
  final bool isDeleted;

  const Room({
    required this.id,
    required this.hotelId,
    required this.name,
    required this.capacity,
    this.bedType,
    this.area,
    this.price,
    this.discountPrice,
    this.vrUrl,
    this.mainImage,
    required this.gallery,
    required this.facilities,
    required this.isAvailable,
    required this.createdAt,
    required this.isDeleted,
  });

  Room copyWith({
    String? id,
    String? hotelId,
    String? name,
    int? capacity,
    String? bedType,
    int? area,
    double? price,
    double? discountPrice,
    String? vrUrl,
    String? mainImage,
    List<String>? gallery,
    Map<String, dynamic>? facilities,
    bool? isAvailable,
    DateTime? createdAt,
    bool? isDeleted,
  }) {
    return Room(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      name: name ?? this.name,
      capacity: capacity ?? this.capacity,
      bedType: bedType ?? this.bedType,
      area: area ?? this.area,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      vrUrl: vrUrl ?? this.vrUrl,
      mainImage: mainImage ?? this.mainImage,
      gallery: gallery ?? this.gallery,
      facilities: facilities ?? this.facilities,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  List<Object?> get props => [id, hotelId, name, price, isDeleted];
}
