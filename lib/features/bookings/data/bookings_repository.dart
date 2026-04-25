import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/features/bookings/data/booking.dart';

import 'booking_model.dart';

abstract class BookingsRepository {
  Future<Either<Failure, List<BookingModel>>> getBookings();
  Future<Either<Failure, void>> deleteBooking(String id);
}
