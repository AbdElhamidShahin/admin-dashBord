import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/hotels/data/models/hotel.dart';

abstract class HotelsRepository {
  Future<Either<Failure, List<Hotel>>> getHotels({String? cityId});
  Future<Either<Failure, Hotel>> saveHotel({
    required Hotel hotel,
    List<Uint8List>? imageBytesList,
    List<String>? imageExtensions,
    bool isUpdate = false,
  });
  Future<Either<Failure, void>> deleteHotel(String id);
}
