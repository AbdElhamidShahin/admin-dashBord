import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../entities/booking.dart';

abstract class BookingsRepository {
  Future<Either<Failure, List<Booking>>> getBookings();
  Future<Either<Failure, void>> deleteBooking(String id);
}
