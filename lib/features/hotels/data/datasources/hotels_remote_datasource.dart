import '../../../../core/services/supabase_service.dart';
import '../../../../core/utils/app_constants.dart';
import '../models/hotel_model.dart';

abstract class HotelsRemoteDatasource {
  Future<List<HotelModel>> getHotels({String? cityId});
  Future<HotelModel> createHotel(Map<String, dynamic> data);
  Future<HotelModel> updateHotel(String id, Map<String, dynamic> data);
  Future<void> deleteHotel(String id);
}

class HotelsRemoteDatasourceImpl implements HotelsRemoteDatasource {
  final _client = SupabaseService.client;

  @override
  Future<List<HotelModel>> getHotels({String? cityId}) async {
    var query = _client
        .from(AppConstants.hotelsTable)
        .select()
        .eq('is_deleted', false);
    if (cityId != null) {
      query = query.eq('city_id', cityId);
    }
    final data = await query.order('created_at', ascending: false);
    return (data as List).map((e) => HotelModel.fromJson(e)).toList();
  }

  @override
  Future<HotelModel> createHotel(Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.hotelsTable)
        .insert(data)
        .select()
        .single();
    return HotelModel.fromJson(response);
  }

  @override
  Future<HotelModel> updateHotel(String id, Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.hotelsTable)
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return HotelModel.fromJson(response);
  }

  @override
  Future<void> deleteHotel(String id) async {
    await _client
        .from(AppConstants.hotelsTable)
        .update({'is_deleted': true})
        .eq('id', id);
  }
}
