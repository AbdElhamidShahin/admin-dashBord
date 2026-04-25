import 'package:equatable/equatable.dart';

class City extends Equatable {
  final String id;
  final String name;
  final String? imageUrl;
  final int hotelsCount;
  final DateTime createdAt;
  final bool isDeleted;

  const City({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.hotelsCount,
    required this.createdAt,
    required this.isDeleted,
  });

  City copyWith({
    String? id,
    String? name,
    String? imageUrl,
    int? hotelsCount,
    DateTime? createdAt,
    bool? isDeleted,
  }) {
    return City(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      hotelsCount: hotelsCount ?? this.hotelsCount,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  List<Object?> get props => [id, name, imageUrl, hotelsCount, createdAt, isDeleted];
}
