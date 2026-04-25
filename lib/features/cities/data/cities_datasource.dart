import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/features/cities/data/city_model.dart';

abstract class CitiesRemoteDatasource {
  Future<List<CityModel>> getCities();
  Future<CityModel> createCity(Map<String, dynamic> data);
  Future<CityModel> updateCity(String id, Map<String, dynamic> data);
  Future<void> deleteCity(String id);
}

class CitiesRemoteDatasourceImpl implements CitiesRemoteDatasource {
  final _client = SupabaseService.client;

  @override
  Future<List<CityModel>> getCities() async {
    final data = await _client
        .from(AppConstants.citiesTable)
        .select()
        .eq('is_deleted', false)
        .order('created_at', ascending: false);
    return (data as List).map((e) => CityModel.fromJson(e)).toList();
  }

  @override
  Future<CityModel> createCity(Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.citiesTable)
        .insert(data)
        .select()
        .single();
    return CityModel.fromJson(response);
  }

  @override
  Future<CityModel> updateCity(String id, Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.citiesTable)
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return CityModel.fromJson(response);
  }

  @override
  Future<void> deleteCity(String id) async {
    await _client
        .from(AppConstants.citiesTable)
        .update({'is_deleted': true})
        .eq('id', id);
  }
}
