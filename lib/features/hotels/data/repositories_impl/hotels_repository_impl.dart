import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import 'package:admin_dashboard/core/services/storage_service.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/hotels/data/models/hotel.dart';
import 'package:admin_dashboard/features/hotels/data/repositories/hotels_repository.dart';
import 'package:admin_dashboard/features/hotels/data/services/hotels_service.dart';

class HotelsRepositoryImpl implements HotelsRepository {
  final HotelsService service;
  final StorageService storageService;
  final _uuid = const Uuid();

  HotelsRepositoryImpl(this.service, this.storageService);

  @override
  Future<Either<Failure, List<Hotel>>> getHotels({String? cityId}) async {
    try {
      final hotels = await service.getHotels(cityId: cityId);
      return Right(hotels);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Hotel>> saveHotel({
    required Hotel hotel,
    List<Uint8List>? imageBytesList,
    List<String>? imageExtensions,
    bool isUpdate = false,
  }) async {
    try {
      List<String> imageUrls = List.from(hotel.mainImages);

      if (imageBytesList != null && imageExtensions != null) {
        for (int i = 0; i < imageBytesList.length; i++) {
          final path = 'hotels/${_uuid.v4()}.${imageExtensions[i]}';
          final result = await storageService.uploadFile(
            bucket: AppConstants.hotelsBucket,
            path: path,
            bytes: imageBytesList[i],
            contentType: 'image/${imageExtensions[i]}',
          );
          result.fold(
            (f) => throw Exception(f.message),
            (url) => imageUrls.add(url),
          );
        }
      }

      final data = hotel.toJson();
      data['main_images'] = imageUrls;

      final saved = isUpdate
          ? await service.updateHotelById(hotel.id, data)
          : await service.insertHotel(data);

      return Right(saved);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteHotel(String id) async {
    try {
      await service.softDeleteHotel(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
