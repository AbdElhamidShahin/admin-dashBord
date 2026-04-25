import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/cities/data/city.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';
import '../data/cities_usecases.dart';
import 'cities_state.dart';

class CitiesCubit extends Cubit<CitiesState> {
  final GetCitiesUseCase getCitiesUseCase;
  final CreateCityUseCase createCityUseCase;
  final UpdateCityUseCase updateCityUseCase;
  final DeleteCityUseCase deleteCityUseCase;

  CitiesCubit({
    required this.getCitiesUseCase,
    required this.createCityUseCase,
    required this.updateCityUseCase,
    required this.deleteCityUseCase,
  }) : super(const CitiesInitial());

  List<City> get _currentCities {
    final s = state;
    if (s is CitiesLoaded) return s.cities;
    if (s is CityActionLoading) return s.cities;
    if (s is CityActionSuccess) return s.cities;
    if (s is CityActionError) return s.cities;
    return [];
  }

  Future<void> loadCities() async {
    emit(const CitiesLoading());
    final result = await getCitiesUseCase(const NoParams());
    result.fold(
      (failure) => emit(CitiesError(failure.message)),
      (cities) => emit(CitiesLoaded(cities)),
    );
  }

  Future<void> createCity({
    required String name,
    Uint8List? imageBytes,
    String? imageExtension,
  }) async {
    final cities = List<City>.from(_currentCities);
    emit(CityActionLoading(cities));
    final result = await createCityUseCase(CreateCityParams(
      name: name,
      imageBytes: imageBytes,
      imageExtension: imageExtension,
    ));
    result.fold(
      (failure) => emit(CityActionError(cities, failure.message)),
      (city) {
        final updated = [city, ...cities];
        emit(CityActionSuccess(updated, 'City created successfully'));
      },
    );
  }

  Future<void> updateCity({
    required String id,
    required String name,
    Uint8List? imageBytes,
    String? imageExtension,
    String? existingImageUrl,
  }) async {
    final cities = List<City>.from(_currentCities);
    emit(CityActionLoading(cities));
    final result = await updateCityUseCase(UpdateCityParams(
      id: id,
      name: name,
      imageBytes: imageBytes,
      imageExtension: imageExtension,
      existingImageUrl: existingImageUrl,
    ));
    result.fold(
      (failure) => emit(CityActionError(cities, failure.message)),
      (updatedCity) {
        final updated =
            cities.map((c) => c.id == id ? updatedCity : c).toList();
        emit(CityActionSuccess(updated, 'City updated successfully'));
      },
    );
  }

  Future<void> deleteCity(String id) async {
    final cities = List<City>.from(_currentCities);
    emit(CityActionLoading(cities));
    final result = await deleteCityUseCase(id);
    result.fold(
      (failure) => emit(CityActionError(cities, failure.message)),
      (_) {
        final updated = cities.where((c) => c.id != id).toList();
        emit(CityActionSuccess(updated, 'City deleted successfully'));
      },
    );
  }
}
