class Hotel {
  final String id;
  final String cityId; // تم التعديل من cityName لـ cityId ليطابق قاعدة البيانات
  final String? cityName; // للحفاظ على اسم المدينة عند العرض (Join)
  final String name;
  final String description;
  final String address;
  final double lat;
  final double lng;
  final List<String> mainImages; // مطابق لاسم main_images
  final double rating;
  final int reviewsCount;
  final String category;
  final String? cancellationPolicy;
  final Map<String, dynamic> amenities;
  final List<String> views;
  final double priceStartsFrom;
  final String location; // رابط جوجل ماب

  Hotel({
    required this.id,
    required this.cityId,
    this.cityName,
    required this.name,
    required this.description,
    required this.address,
    required this.lat,
    required this.lng,
    required this.mainImages,
    required this.rating,
    required this.reviewsCount,
    required this.category,
    this.cancellationPolicy,
    required this.amenities,
    required this.views,
    required this.priceStartsFrom,
    required this.location,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: json['id']?.toString() ?? '',
      cityId: json['city_id']?.toString() ?? '',
      // لو عامل Join مع جدول المدن هيقرأ الاسم من هنا
      cityName: json['cities'] != null ? json['cities']['name'] : null,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      lat: (json['lat'] as num? ?? 0.0).toDouble(),
      lng: (json['lng'] as num? ?? 0.0).toDouble(),
      mainImages: json['main_images'] != null ? List<String>.from(json['main_images']) : [],
      rating: (json['rating'] as num? ?? 0.0).toDouble(),
      reviewsCount: (json['reviews_count'] as int? ?? 0),
      category: json['category'] ?? 'Popular',
      cancellationPolicy: json['cancellation_policy'],
      amenities: json['amenities'] as Map<String, dynamic>? ?? {},
      views: json['views'] != null ? List<String>.from(json['views']) : [],
      priceStartsFrom: (json['price_starts_from'] as num? ?? 0.0).toDouble(),
      location: json['location'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'city_id': cityId,
      'name': name,
      'description': description,
      'address': address,
      'lat': lat,
      'lng': lng,
      'main_images': mainImages,
      'rating': rating,
      'reviews_count': reviewsCount,
      'category': category,
      'cancellation_policy': cancellationPolicy,
      'amenities': amenities,
      'views': views,
      'price_starts_from': priceStartsFrom,
      'location': location,
    };

    // الشرط ده هو اللي هيحل المشكلة:
    // لو الـ id موجود (حالة التعديل) بنضيفه، لو مش موجود (حالة الإضافة) بنشيله تماماً
    if (id.isNotEmpty) {
      data['id'] = id;
    }

    return data;
  }
}