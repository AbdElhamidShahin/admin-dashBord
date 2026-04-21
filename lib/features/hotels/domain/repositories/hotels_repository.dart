import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../entities/hotel.dart';

abstract class HotelsRepository {
  Future<Either<Failure, List<Hotel>>> getHotels({String? cityId});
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
  });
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
  });
  Future<Either<Failure, void>> deleteHotel(String id);
}
