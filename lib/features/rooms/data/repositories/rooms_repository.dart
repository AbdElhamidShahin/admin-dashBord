import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/rooms/data/models/room.dart';

abstract class RoomsRepository {
  Future<Either<Failure, List<Room>>> getRooms({String? hotelId});
  Future<Either<Failure, Room>> createRoom({
    required String hotelId,
    required String name,
    required int capacity,
    String? bedType,
    int? area,
    double? price,
    double? discountPrice,
    String? vrUrl,
    Map<String, dynamic>? facilities,
    Uint8List? mainImageBytes,
    String? mainImageExtension,
    List<Uint8List>? galleryBytesList,
    List<String>? galleryExtensions,
  });
  Future<Either<Failure, Room>> updateRoom({
    required String id,
    required String hotelId,
    required String name,
    required int capacity,
    String? bedType,
    int? area,
    double? price,
    double? discountPrice,
    String? vrUrl,
    Map<String, dynamic>? facilities,
    bool? isAvailable,
    Uint8List? mainImageBytes,
    String? mainImageExtension,
    String? existingMainImage,
    List<Uint8List>? newGalleryBytesList,
    List<String>? newGalleryExtensions,
    List<String>? existingGallery,
  });
  Future<Either<Failure, void>> deleteRoom(String id);
}
