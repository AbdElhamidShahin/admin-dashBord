import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/features/bookings/data/booking_model.dart';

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
      print("Error Detail: $e"); // عشان لو فيه غلط في أسماء الجداول تعرفه من هنا
      throw Exception('تعذّر جلب البيانات: $e');
    }
  }

  @override
  Future<void> deleteBooking(String id) async {
    await _client.from('bookings').delete().eq('id', id);
  }
}