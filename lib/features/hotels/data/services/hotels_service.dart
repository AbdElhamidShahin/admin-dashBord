import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/features/hotels/data/models/hotel.dart';

class HotelsService {
  final _client = SupabaseService.client;

  Future<List<Hotel>> getHotels({String? cityId}) async {
    var query = _client
        .from(AppConstants.hotelsTable)
        .select()
        .eq('is_deleted', false);
    if (cityId != null) query = query.eq('city_id', cityId);

    final data = await query.order('created_at', ascending: false);
    return (data as List).map((e) => Hotel.fromJson(e)).toList();
  }

  Future<Hotel> insertHotel(Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.hotelsTable)
        .insert(data)
        .select()
        .single();
    return Hotel.fromJson(response);
  }

  Future<Hotel> updateHotelById(String id, Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.hotelsTable)
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return Hotel.fromJson(response);
  }

  Future<void> softDeleteHotel(String id) async {
    await _client
        .from(AppConstants.hotelsTable)
        .update({'is_deleted': true}).eq('id', id);
  }
}
