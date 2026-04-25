import 'package:equatable/equatable.dart';
import 'package:admin_dashboard/features/cities/data/city.dart';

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
