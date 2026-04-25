import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'supabase_service.dart';

class StorageService {
  final _storage = SupabaseService.client.storage;

  Future<Either<Failure, String>> uploadFile({
    required String bucket,
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    try {
      await _storage.from(bucket).uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: true),
          );
      final url = _storage.from(bucket).getPublicUrl(path);
      return Right(url);
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }

  Future<Either<Failure, void>> deleteFile({
    required String bucket,
    required String path,
  }) async {
    try {
      await _storage.from(bucket).remove([path]);
      return const Right(null);
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }

  String extractPathFromUrl(String url, String bucket) {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments;
    final bucketIndex = segments.indexOf(bucket);
    if (bucketIndex == -1) return '';
    return segments.sublist(bucketIndex + 1).join('/');
  }
}
