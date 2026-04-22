import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/booking.dart';
import '../repositories/bookings_repository.dart';

class GetBookingsUseCase extends UseCase<List<Booking>, NoParams> {
  final BookingsRepository repository;
  GetBookingsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Booking>>> call(NoParams params) =>
      repository.getBookings();
}

class DeleteBookingUseCase extends UseCase<void, String> {
  final BookingsRepository repository;
  DeleteBookingUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String id) =>
      repository.deleteBooking(id);
}
