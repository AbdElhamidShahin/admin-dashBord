class Hotel {
  final String id;
  final String name;
  final String? description;
  final String cityId;
  final String? address;
  final double? priceStartsFrom;
  final double? lat;
  final double? lng;
  final List<String> mainImages;
  final Map<String, dynamic>? amenities;
  final String? cancellationPolicy;
  final List<String>? views;

  // الحقول الجديدة اللي كانت ناقصة:
  final int? reviewCount;     // عدد المراجعات
  final double? rating;       // التقييم
  final String? locationUrl;  // رابط الخريطة

  Hotel({
    required this.id,
    required this.name,
    this.description,
    required this.cityId,
    this.address,
    this.priceStartsFrom,
    this.lat,
    this.lng,
    required this.mainImages,
    this.amenities,
    this.cancellationPolicy,
    this.views,
    // ضيفهم في الـ Constructor
    this.reviewCount,
    this.rating,
    this.locationUrl,
  });

  // لو عندك FromJson ضروري تضيفهم فيه عشان الداتا تقرأ من السيرفر/فايبربيز
  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      cityId: json['cityId'] ?? '',
      address: json['address'],
      priceStartsFrom: (json['priceStartsFrom'] as num?)?.toDouble(),
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      mainImages: List<String>.from(json['mainImages'] ?? []),
      amenities: json['amenities'],
      cancellationPolicy: json['cancellationPolicy'],
      views: json['views'] != null ? List<String>.from(json['views']) : null,
      // القادم هو الجديد:
      reviewCount: json['reviewCount'] as int?,
      rating: (json['rating'] as num?)?.toDouble(),
      locationUrl: json['locationUrl'] as String?,
    );
  }

  // وكمان في الـ ToJson عشان لما تيجي تعمل Save
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'cityId': cityId,
      'address': address,
      'priceStartsFrom': priceStartsFrom,
      'lat': lat,
      'lng': lng,
      'mainImages': mainImages,
      'amenities': amenities,
      'cancellationPolicy': cancellationPolicy,
      'views': views,
      'reviewCount': reviewCount,
      'rating': rating,
      'locationUrl': locationUrl,
    };
  }
}