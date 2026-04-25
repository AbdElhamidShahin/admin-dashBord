import 'dart:typed_data';
import 'package:admin_dashboard/features/rooms/data/rooms_datasource.dart';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import 'package:admin_dashboard/core/services/storage_service.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/rooms/data/room.dart';
import 'package:admin_dashboard/features/rooms/data/rooms_repository.dart';

class RoomsRepositoryImpl implements RoomsRepository {
  final RoomsRemoteDatasource datasource;
  final StorageService storageService;
  final _uuid = const Uuid();

  RoomsRepositoryImpl(this.datasource, this.storageService);

  Future<String?> _uploadSingle(Uint8List bytes, String ext) async {
    final path = 'rooms/${_uuid.v4()}.$ext';
    String? url;
    final result = await storageService.uploadFile(
      bucket: AppConstants.roomsBucket,
      path: path,
      bytes: bytes,
      contentType: 'image/$ext',
    );
    result.fold(
      (f) => throw Exception(f.message),
      (u) => url = u,
    );
    return url;
  }

  Future<List<String>> _uploadMany(
      List<Uint8List> bytesList, List<String> exts) async {
    final urls = <String>[];
    for (int i = 0; i < bytesList.length; i++) {
      final url = await _uploadSingle(bytesList[i], exts[i]);
      if (url != null) urls.add(url);
    }
    return urls;
  }

  @override
  Future<Either<Failure, List<Room>>> getRooms({String? hotelId}) async {
    try {
      final rooms = await datasource.getRooms(hotelId: hotelId);
      return Right(rooms.map((r) => r.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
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
  }) async {
    try {
      String? mainImageUrl;
      if (mainImageBytes != null && mainImageExtension != null) {
        mainImageUrl = await _uploadSingle(mainImageBytes, mainImageExtension);
      }

      List<String> galleryUrls = [];
      if (galleryBytesList != null && galleryExtensions != null) {
        galleryUrls = await _uploadMany(galleryBytesList, galleryExtensions);
      }

      final data = {
        'hotel_id': hotelId,
        'name': name,
        'capacity': capacity,
        if (bedType != null) 'bed_type': bedType,
        if (area != null) 'area': area,
        if (price != null) 'price': price,
        if (discountPrice != null) 'discount_price': discountPrice,
        if (vrUrl != null) 'vr_url': vrUrl,
        if (mainImageUrl != null) 'main_image': mainImageUrl,
        if (galleryUrls.isNotEmpty) 'gallery': galleryUrls,
        if (facilities != null && facilities.isNotEmpty) 'facilities': facilities,
      };

      final model = await datasource.createRoom(data);
      return Right(model.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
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
  }) async {
    try {
      String? mainImageUrl = existingMainImage;
      if (mainImageBytes != null && mainImageExtension != null) {
        mainImageUrl = await _uploadSingle(mainImageBytes, mainImageExtension);
      }

      List<String> newGalleryUrls = [];
      if (newGalleryBytesList != null && newGalleryExtensions != null) {
        newGalleryUrls = await _uploadMany(newGalleryBytesList, newGalleryExtensions);
      }

      final allGallery = [...?existingGallery, ...newGalleryUrls];

      final data = {
        'hotel_id': hotelId,
        'name': name,
        'capacity': capacity,
        if (bedType != null) 'bed_type': bedType,
        if (area != null) 'area': area,
        if (price != null) 'price': price,
        if (discountPrice != null) 'discount_price': discountPrice,
        if (vrUrl != null) 'vr_url': vrUrl,
        if (isAvailable != null) 'is_available': isAvailable,
        if (mainImageUrl != null) 'main_image': mainImageUrl,
        if (allGallery.isNotEmpty) 'gallery': allGallery,
        if (facilities != null) 'facilities': facilities,
      };

      final model = await datasource.updateRoom(id, data);
      return Right(model.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRoom(String id) async {
    try {
      await datasource.deleteRoom(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
