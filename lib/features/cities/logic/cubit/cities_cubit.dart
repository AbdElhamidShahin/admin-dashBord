import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/cities/data/models/city.dart';
import 'package:admin_dashboard/features/cities/data/repositories/cities_repository.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class CitiesState extends Equatable {
  const CitiesState();
  @override
  List<Object?> get props => [];
}

class CitiesInitial extends CitiesState {
  const CitiesInitial();
}

class CitiesLoading extends CitiesState {
  const CitiesLoading();
}

class CitiesLoaded extends CitiesState {
  final List<City> cities;
  const CitiesLoaded(this.cities);
  @override
  List<Object> get props => [cities];
}

class CitiesError extends CitiesState {
  final String message;
  const CitiesError(this.message);
  @override
  List<Object> get props => [message];
}

class CityActionLoading extends CitiesState {
  final List<City> cities;
  const CityActionLoading(this.cities);
  @override
  List<Object> get props => [cities];
}

class CityActionSuccess extends CitiesState {
  final List<City> cities;
  final String message;
  const CityActionSuccess(this.cities, this.message);
  @override
  List<Object> get props => [cities, message];
}

class CityActionError extends CitiesState {
  final List<City> cities;
  final String message;
  const CityActionError(this.cities, this.message);
  @override
  List<Object> get props => [cities, message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

/// ✅ Calls Repository directly — no UseCases needed.
class CitiesCubit extends Cubit<CitiesState> {
  final CitiesRepository repository;

  CitiesCubit(this.repository) : super(const CitiesInitial());

  List<City> get _current {
    final s = state;
    if (s is CitiesLoaded) return s.cities;
    if (s is CityActionLoading) return s.cities;
    if (s is CityActionSuccess) return s.cities;
    if (s is CityActionError) return s.cities;
    return [];
  }

  Future<void> loadCities() async {
    emit(const CitiesLoading());
    final result = await repository.getCities();
    result.fold(
      (f) => emit(CitiesError(f.message)),
      (cities) => emit(CitiesLoaded(cities)),
    );
  }

  Future<void> createCity({
    required String name,
    Uint8List? imageBytes,
    String? imageExtension,
  }) async {
    final cities = List<City>.from(_current);
    emit(CityActionLoading(cities));
    final result = await repository.createCity(
      name: name,
      imageBytes: imageBytes,
      imageExtension: imageExtension,
    );
    result.fold(
      (f) => emit(CityActionError(cities, f.message)),
      (city) => emit(CityActionSuccess([city, ...cities], 'تم إضافة المدينة بنجاح')),
    );
  }

  Future<void> updateCity({
    required String id,
    required String name,
    Uint8List? imageBytes,
    String? imageExtension,
    String? existingImageUrl,
  }) async {
    final cities = List<City>.from(_current);
    emit(CityActionLoading(cities));
    final result = await repository.updateCity(
      id: id,
      name: name,
      imageBytes: imageBytes,
      imageExtension: imageExtension,
      existingImageUrl: existingImageUrl,
    );
    result.fold(
      (f) => emit(CityActionError(cities, f.message)),
      (updated) {
        final list = cities.map((c) => c.id == id ? updated : c).toList();
        emit(CityActionSuccess(list, 'تم تعديل المدينة بنجاح'));
      },
    );
  }

  Future<void> deleteCity(String id) async {
    final cities = List<City>.from(_current);
    emit(CityActionLoading(cities));
    final result = await repository.deleteCity(id);
    result.fold(
      (f) => emit(CityActionError(cities, f.message)),
      (_) {
        final list = cities.where((c) => c.id != id).toList();
        emit(CityActionSuccess(list, 'تم حذف المدينة بنجاح'));
      },
    );
  }
}
