import 'package:dartz/dartz.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';
import 'package:admin_dashboard/features/bookings/data/booking.dart';
import 'package:admin_dashboard/features/bookings/data/bookings_repository.dart';

import 'booking_model.dart';

class GetBookingsUseCase extends UseCase<List<BookingModel>, NoParams> {
  final BookingsRepository repository;
  GetBookingsUseCase(this.repository);

  @override
  Future<Either<Failure, List<BookingModel>>> call(NoParams params) =>
      repository.getBookings();
}

class DeleteBookingUseCase extends UseCase<void, String> {
  final BookingsRepository repository;
  DeleteBookingUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String id) =>
      repository.deleteBooking(id);
}
