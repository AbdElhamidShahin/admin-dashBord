import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/core/services/storage_service.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'hotel.dart';

class HotelsRepository {
  final _client = SupabaseService.client;
  final StorageService storageService;
  final _uuid = const Uuid();

  HotelsRepository(this.storageService);

  Future<Either<Failure, List<Hotel>>> getHotels({String? cityId}) async {
    try {
      var query = _client.from(AppConstants.hotelsTable).select().eq('is_deleted', false);
      if (cityId != null) query = query.eq('city_id', cityId);

      final data = await query.order('created_at', ascending: false);
      return Right((data as List).map((e) => Hotel.fromJson(e)).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, Hotel>> saveHotel({required Hotel hotel, List<Uint8List>? imageBytesList, List<String>? imageExtensions, bool isUpdate = false}) async {
    try {
      List<String> imageUrls = hotel.mainImages;

      // رفع الصور إن وجدت
      if (imageBytesList != null && imageExtensions != null) {
        for (int i = 0; i < imageBytesList.length; i++) {
          final path = 'hotels/${_uuid.v4()}.${imageExtensions[i]}';
          final result = await storageService.uploadFile(
            bucket: AppConstants.hotelsBucket,
            path: path,
            bytes: imageBytesList[i],
            contentType: 'image/${imageExtensions[i]}',
          );
          result.fold((f) => throw Exception(f.message), (url) => imageUrls.add(url));
        }
      }

      final data = hotel.toJson();
      data['main_images'] = imageUrls;

      final response = isUpdate
          ? await _client.from(AppConstants.hotelsTable).update(data).eq('id', hotel.id).select().single()
          : await _client.from(AppConstants.hotelsTable).insert(data).select().single();

      return Right(Hotel.fromJson(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, void>> deleteHotel(String id) async {
    try {
      await _client.from(AppConstants.hotelsTable).update({'is_deleted': true}).eq('id', id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}