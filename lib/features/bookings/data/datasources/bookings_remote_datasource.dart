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
    final data = await _client
        .from('bookings')
        .select()
        .order('created_at', ascending: false);
    return (data as List).map((e) => BookingModel.fromJson(e)).toList();
  }

  @override
  Future<void> deleteBooking(String id) async {
    await _client.from('bookings').delete().eq('id', id);
  }
}
