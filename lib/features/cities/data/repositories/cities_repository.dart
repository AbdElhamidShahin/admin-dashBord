import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/cities/data/models/city.dart';

abstract class CitiesRepository {
  Future<Either<Failure, List<City>>> getCities();
  Future<Either<Failure, City>> createCity({
    required String name,
    Uint8List? imageBytes,
    String? imageExtension,
  });
  Future<Either<Failure, City>> updateCity({
    required String id,
    required String name,
    Uint8List? imageBytes,
    String? imageExtension,
    String? existingImageUrl,
  });
  Future<Either<Failure, void>> deleteCity(String id);
}
