import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/failures.dart';
import '../../domain/entities/city.dart';
import '../../domain/repositories/cities_repository.dart';
import '../datasources/cities_remote_datasource.dart';

class CitiesRepositoryImpl implements CitiesRepository {
  final CitiesRemoteDatasource datasource;
  final StorageService storageService;
  final _uuid = const Uuid();

  CitiesRepositoryImpl(this.datasource, this.storageService);

  @override
  Future<Either<Failure, List<City>>> getCities() async {
    try {
      final cities = await datasource.getCities();
      return Right(cities.map((e) => e.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, City>> createCity({
    required String name,
    Uint8List? imageBytes,
    String? imageExtension,
  }) async {
    try {
      String? imageUrl;
      if (imageBytes != null && imageExtension != null) {
        final path = 'cities/${_uuid.v4()}.$imageExtension';
        final uploadResult = await storageService.uploadFile(
          bucket: AppConstants.citiesBucket,
          path: path,
          bytes: imageBytes,
          contentType: 'image/$imageExtension',
        );
        uploadResult.fold(
          (failure) => throw Exception(failure.message),
          (url) => imageUrl = url,
        );
      }
      final model = await datasource.createCity({
        'name': name,
        if (imageUrl != null) 'image_url': imageUrl,
      });
      return Right(model.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, City>> updateCity({
    required String id,
    required String name,
    Uint8List? imageBytes,
    String? imageExtension,
    String? existingImageUrl,
  }) async {
    try {
      String? imageUrl = existingImageUrl;
      if (imageBytes != null && imageExtension != null) {
        final path = 'cities/${_uuid.v4()}.$imageExtension';
        final uploadResult = await storageService.uploadFile(
          bucket: AppConstants.citiesBucket,
          path: path,
          bytes: imageBytes,
          contentType: 'image/$imageExtension',
        );
        uploadResult.fold(
          (failure) => throw Exception(failure.message),
          (url) => imageUrl = url,
        );
      }
      final model = await datasource.updateCity(id, {
        'name': name,
        if (imageUrl != null) 'image_url': imageUrl,
      });
      return Right(model.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCity(String id) async {
    try {
      await datasource.deleteCity(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
