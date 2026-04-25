import '../../../../core/services/supabase_service.dart';
import '../models/booking_model.dart';

abstract class BookingsRemoteDatasource {
  Future<List<BookingModel>> getBookings();
  Future<void> deleteBooking(String id);
}

class BookingsRemoteDatasourceImpl implements BookingsRemoteDatasource {
  final _client = SupabaseService.client;

  @override
  Future<List<BookingModel>> getBookings() async {
    try {
      final data = await _client
          .from('bookings')
          .select(
            'id, user_ id, hotel_name, room_id, check_in, check_out, '
            'total_amount, status, payment_status, payment_method, created_at, '
            'profiles!left(full_name)',
          )
          .order('created_at', ascending: false);

      return (data as List).map((e) {
        final profileName =
            (e['profiles'] as Map<String, dynamic>?)?['full_name'] as String?;
        return BookingModel.fromJsonWithName(e, profileName);
      }).toList();
    } catch (_) {
      // Fallback: plain select — userName will be null, UI shows safe fallback
      final data = await _client
          .from('bookings')
          .select()
          .order('created_at', ascending: false);
      return (data as List).map((e) => BookingModel.fromJson(e)).toList();
    }
  }

  @override
  Future<void> deleteBooking(String id) async {
    await _client.from('bookings').delete().eq('id', id);
  }
}
