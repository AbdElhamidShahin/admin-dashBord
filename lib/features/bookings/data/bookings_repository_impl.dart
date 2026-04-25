import 'package:dartz/dartz.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/failures.dart';
import 'booking_model.dart';
import 'bookings_datasource.dart';
import 'bookings_repository.dart';

class BookingsRepositoryImpl implements BookingsRepository {
  final BookingsRemoteDatasource datasource;
  BookingsRepositoryImpl(this.datasource);

  @override
  Future<Either<Failure, List<BookingModel>>> getBookings() async {
    try {
      final bookings = await datasource.getBookings();

      final resolved = bookings.map((b) {
        if (b.userName != null && b.userName!.isNotEmpty) return b;

        final uid = b.userId;
        return b.copyWith(
          userName: uid.length > 8 ? 'User: ${uid.substring(0, 5)}' : uid,
        );
      }).toList();

      return Right(resolved);
    } catch (e) {
      return Left(ServerFailure('حدث خطأ أثناء معالجة البيانات: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBooking(String id) async {
    try {
      await datasource.deleteBooking(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('تعذر حذف الحجز'));
    }
  }
}