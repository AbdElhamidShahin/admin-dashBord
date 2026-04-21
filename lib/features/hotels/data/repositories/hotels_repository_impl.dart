import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/failures.dart';
import '../../domain/entities/hotel.dart';
import '../../domain/repositories/hotels_repository.dart';
import '../datasources/hotels_remote_datasource.dart';

class HotelsRepositoryImpl implements HotelsRepository {
  final HotelsRemoteDatasource datasource;
  final StorageService storageService;
  final _uuid = const Uuid();

  HotelsRepositoryImpl(this.datasource, this.storageService);

  @override
  Future<Either<Failure, List<Hotel>>> getHotels({String? cityId}) async {
    try {
      final hotels = await datasource.getHotels(cityId: cityId);
      return Right(hotels.map((e) => e.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<List<String>> _uploadImages(
      List<Uint8List> bytesList, List<String> extensions) async {
    final urls = <String>[];
    for (int i = 0; i < bytesList.length; i++) {
      final path = 'hotels/${_uuid.v4()}.${extensions[i]}';
      final result = await storageService.uploadFile(
        bucket: AppConstants.hotelsBucket,
        path: path,
        bytes: bytesList[i],
        contentType: 'image/${extensions[i]}',
      );
      result.fold(
        (failure) => throw Exception(failure.message),
        (url) => urls.add(url),
      );
    }
    return urls;
  }

  @override
  Future<Either<Failure, Hotel>> createHotel({
    required String cityId,
    required String name,
    String? description,
    String? address,
    double? lat,
    double? lng,
    String? category,
    String? cancellationPolicy,
    double? priceStartsFrom,
    List<Uint8List>? imageBytesList,
    List<String>? imageExtensions,
  }) async {
    try {
      List<String> imageUrls = [];
      if (imageBytesList != null && imageExtensions != null) {
        imageUrls = await _uploadImages(imageBytesList, imageExtensions);
      }

      final data = {
        'city_id': cityId,
        'name': name,
        if (description != null) 'description': description,
        if (address != null) 'address': address,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        'category': category ?? 'Popular',
        if (cancellationPolicy != null) 'cancellation_poli': cancellationPolicy,
        if (priceStartsFrom != null) 'price_starts_fron': priceStartsFrom,
        if (imageUrls.isNotEmpty) 'main_images': imageUrls,
      };

      final model = await datasource.createHotel(data);
      return Right(model.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Hotel>> updateHotel({
    required String id,
    required String cityId,
    required String name,
    String? description,
    String? address,
    double? lat,
    double? lng,
    String? category,
    String? cancellationPolicy,
    double? priceStartsFrom,
    List<Uint8List>? newImageBytesList,
    List<String>? newImageExtensions,
    List<String>? existingImages,
  }) async {
    try {
      List<String> newUrls = [];
      if (newImageBytesList != null && newImageExtensions != null) {
        newUrls = await _uploadImages(newImageBytesList, newImageExtensions);
      }

      final allImages = [...?existingImages, ...newUrls];

      final data = {
        'city_id': cityId,
        'name': name,
        if (description != null) 'description': description,
        if (address != null) 'address': address,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        'category': category ?? 'Popular',
        if (cancellationPolicy != null) 'cancellation_poli': cancellationPolicy,
        if (priceStartsFrom != null) 'price_starts_fron': priceStartsFrom,
        if (allImages.isNotEmpty) 'main_images': allImages,
      };

      final model = await datasource.updateHotel(id, data);
      return Right(model.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteHotel(String id) async {
    try {
      await datasource.deleteHotel(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
