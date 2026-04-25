import 'package:dartz/dartz.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/utils/failures.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/bookings_repository.dart';
import '../datasources/bookings_remote_datasource.dart';

class BookingsRepositoryImpl implements BookingsRepository {
  final BookingsRemoteDatasource datasource;
  BookingsRepositoryImpl(this.datasource);

  @override
  Future<Either<Failure, List<Booking>>> getBookings() async {
    try {
      final bookings = await datasource.getBookings();

      // Fetch users map for relational display (user_id → full_name)
      Map<String, String> usersMap = {};
      try {
        final usersData = await SupabaseService.client
            .from('users')
            .select('id, full_name');
        for (final u in usersData as List) {
          usersMap[u['id'] as String] = u['full_name'] as String? ?? 'Unknown';
        }
      } catch (_) {
        // If users table doesn't exist yet, skip gracefully
      }

      final resolved = bookings.map((b) {
        final name = usersMap[b.userId];
        return b.toEntity().copyWith(userName: name ?? (b.userId.length >= 8 ? b.userId.substring(0, 8) : b.userId));
      }).toList();

      return Right(resolved);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBooking(String id) async {
    try {
      await datasource.deleteBooking(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
