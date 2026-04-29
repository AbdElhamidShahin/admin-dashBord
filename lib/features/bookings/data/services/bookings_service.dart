import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/features/bookings/data/models/booking_model.dart';

/// Layer 1 — Raw Supabase calls only.
class BookingsService {
  final _client = SupabaseService.client;

  Future<List<BookingModel>> getBookings() async {
    try {
      final data = await _client
          .from('bookings')
          .select('''
          *,
          profiles:user_id (full_name, email),
          rooms:room_id (
            name,
            hotels:hotel_id (name)
          )
        ''')
          .order('created_at', ascending: false);

      return (data as List).map((e) => BookingModel.fromJson(e)).toList();
    } catch (e) {
      throw Exception('تعذّر جلب البيانات: $e');
    }
  }

  Future<void> deleteBooking(String id) async {
    await _client.from('bookings').delete().eq('id', id);
  }
}
