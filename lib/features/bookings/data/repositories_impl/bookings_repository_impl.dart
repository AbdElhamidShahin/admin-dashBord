import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/bookings/data/models/booking_model.dart';
import 'package:admin_dashboard/features/bookings/data/repositories/bookings_repository.dart';
import 'package:admin_dashboard/features/bookings/data/services/bookings_service.dart';

class BookingsRepositoryImpl implements BookingsRepository {
  final BookingsService service;
  BookingsRepositoryImpl(this.service);

  @override
  Future<Either<Failure, List<BookingModel>>> getBookings() async {
    try {
      final bookings = await service.getBookings();

      // Fallback display name if profile join returned empty
      final resolved = bookings.map((b) {
        if (b.userName.isNotEmpty) return b;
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
      await service.deleteBooking(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('تعذر حذف الحجز'));
    }
  }
}
