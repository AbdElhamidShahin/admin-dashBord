import 'package:admin_dashboard/features/cities/data/models/city.dart';

class CityModel extends City {
  const CityModel({
    required super.id,
    required super.name,
    super.imageUrl,
    required super.hotelsCount,
    required super.createdAt,
    required super.isDeleted,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: json['image_url'] as String?,
      hotelsCount: (json['hotels_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      isDeleted: json['is_deleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'image_url': imageUrl,
      'hotels_count': hotelsCount,
      'is_deleted': isDeleted,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'name': name,
      if (imageUrl != null) 'image_url': imageUrl,
    };
  }

  City toEntity() => City(
        id: id,
        name: name,
        imageUrl: imageUrl,
        hotelsCount: hotelsCount,
        createdAt: createdAt,
        isDeleted: isDeleted,
      );
}
