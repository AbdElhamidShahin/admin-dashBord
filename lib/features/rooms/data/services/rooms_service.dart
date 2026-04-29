import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/features/rooms/data/models/room_model.dart';

class RoomsService {
  final _client = SupabaseService.client;

  Future<List<RoomModel>> getRooms({String? hotelId}) async {
    var query = _client
        .from(AppConstants.roomsTable)
        .select()
        .eq('is_deleted', false);
    if (hotelId != null) query = query.eq('hotel_id', hotelId);
    final data = await query.order('created_at', ascending: false);
    return (data as List).map((e) => RoomModel.fromJson(e)).toList();
  }

  Future<RoomModel> createRoom(Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.roomsTable)
        .insert(data)
        .select()
        .single();
    return RoomModel.fromJson(response);
  }

  Future<RoomModel> updateRoom(String id, Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.roomsTable)
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return RoomModel.fromJson(response);
  }

  Future<void> deleteRoom(String id) async {
    await _client
        .from(AppConstants.roomsTable)
        .update({'is_deleted': true}).eq('id', id);
  }
}
