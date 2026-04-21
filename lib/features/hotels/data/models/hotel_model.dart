import 'dart:convert';
import '../../domain/entities/hotel.dart';

class HotelModel extends Hotel {
  const HotelModel({
    required super.id,
    required super.cityId,
    required super.name,
    super.description,
    super.address,
    super.lat,
    super.lng,
    required super.mainImages,
    required super.rating,
    required super.reviewsCount,
    required super.category,
    super.cancellationPolicy,
    required super.amenities,
    required super.views,
    super.priceStartsFrom,
    required super.createdAt,
    super.location,
    required super.isDeleted,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    List<String> parseTextArray(dynamic val) {
      if (val == null) return [];
      if (val is List) return val.map((e) => e.toString()).toList();
      if (val is String) {
        try {
          final decoded = jsonDecode(val);
          if (decoded is List) return decoded.map((e) => e.toString()).toList();
        } catch (_) {}
        return [];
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

    return HotelModel(
      id: json['id'] as String,
      cityId: json['city_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      address: json['address'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      mainImages: parseTextArray(json['main_images']),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? 'Popular',
      cancellationPolicy: json['cancellation_poli'] as String?,
      amenities: parseJsonb(json['amenities']),
      views: parseTextArray(json['views']),
      priceStartsFrom: (json['price_starts_fron'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      location: json['location'] as String?,
      isDeleted: json['is_deleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'city_id': cityId,
      'name': name,
      if (description != null) 'description': description,
      if (address != null) 'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (category.isNotEmpty) 'category': category,
      if (cancellationPolicy != null) 'cancellation_poli': cancellationPolicy,
      if (priceStartsFrom != null) 'price_starts_fron': priceStartsFrom,
    };
  }

  Hotel toEntity() => Hotel(
        id: id,
        cityId: cityId,
        name: name,
        description: description,
        address: address,
        lat: lat,
        lng: lng,
        mainImages: mainImages,
        rating: rating,
        reviewsCount: reviewsCount,
        category: category,
        cancellationPolicy: cancellationPolicy,
        amenities: amenities,
        views: views,
        priceStartsFrom: priceStartsFrom,
        createdAt: createdAt,
        location: location,
        isDeleted: isDeleted,
      );
}
