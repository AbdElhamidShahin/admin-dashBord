import 'package:equatable/equatable.dart';

class Hotel extends Equatable {
  final String id;
  final String cityId;
  final String name;
  final String? description;
  final String? address;
  final double? lat;
  final double? lng;
  final List<String> mainImages;
  final double rating;
  final int reviewsCount;
  final String category;
  final String? cancellationPolicy;
  final Map<String, dynamic> amenities;
  final List<String> views;
  final double? priceStartsFrom;
  final DateTime createdAt;
  final String? location;
  final bool isDeleted;

  const Hotel({
    required this.id,
    required this.cityId,
    required this.name,
    this.description,
    this.address,
    this.lat,
    this.lng,
    required this.mainImages,
    required this.rating,
    required this.reviewsCount,
    required this.category,
    this.cancellationPolicy,
    required this.amenities,
    required this.views,
    this.priceStartsFrom,
    required this.createdAt,
    this.location,
    required this.isDeleted,
  });

  Hotel copyWith({
    String? id,
    String? cityId,
    String? name,
    String? description,
    String? address,
    double? lat,
    double? lng,
    List<String>? mainImages,
    double? rating,
    int? reviewsCount,
    String? category,
    String? cancellationPolicy,
    Map<String, dynamic>? amenities,
    List<String>? views,
    double? priceStartsFrom,
    DateTime? createdAt,
    String? location,
    bool? isDeleted,
  }) {
    return Hotel(
      id: id ?? this.id,
      cityId: cityId ?? this.cityId,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      mainImages: mainImages ?? this.mainImages,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      category: category ?? this.category,
      cancellationPolicy: cancellationPolicy ?? this.cancellationPolicy,
      amenities: amenities ?? this.amenities,
      views: views ?? this.views,
      priceStartsFrom: priceStartsFrom ?? this.priceStartsFrom,
      createdAt: createdAt ?? this.createdAt,
      location: location ?? this.location,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  List<Object?> get props => [id, cityId, name, rating, isDeleted];
}
