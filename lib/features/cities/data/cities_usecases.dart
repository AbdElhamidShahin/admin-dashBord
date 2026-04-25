import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';
import 'package:admin_dashboard/features/cities/data/city.dart';
import 'package:admin_dashboard/features/cities/data/cities_repository.dart';

class GetCitiesUseCase extends UseCase<List<City>, NoParams> {
  final CitiesRepository repository;
  GetCitiesUseCase(this.repository);

  @override
  Future<Either<Failure, List<City>>> call(NoParams params) =>
      repository.getCities();
}

class CreateCityUseCase extends UseCase<City, CreateCityParams> {
  final CitiesRepository repository;
  CreateCityUseCase(this.repository);

  @override
  Future<Either<Failure, City>> call(CreateCityParams params) =>
      repository.createCity(
        name: params.name,
        imageBytes: params.imageBytes,
        imageExtension: params.imageExtension,
      );
}

class UpdateCityUseCase extends UseCase<City, UpdateCityParams> {
  final CitiesRepository repository;
  UpdateCityUseCase(this.repository);

  @override
  Future<Either<Failure, City>> call(UpdateCityParams params) =>
      repository.updateCity(
        id: params.id,
        name: params.name,
        imageBytes: params.imageBytes,
        imageExtension: params.imageExtension,
        existingImageUrl: params.existingImageUrl,
      );
}

class DeleteCityUseCase extends UseCase<void, String> {
  final CitiesRepository repository;
  DeleteCityUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String id) => repository.deleteCity(id);
}

class CreateCityParams extends Equatable {
  final String name;
  final Uint8List? imageBytes;
  final String? imageExtension;

  const CreateCityParams({
    required this.name,
    this.imageBytes,
    this.imageExtension,
  });

  @override
  List<Object?> get props => [name, imageBytes, imageExtension];
}

class UpdateCityParams extends Equatable {
  final String id;
  final String name;
  final Uint8List? imageBytes;
  final String? imageExtension;
  final String? existingImageUrl;

  const UpdateCityParams({
    required this.id,
    required this.name,
    this.imageBytes,
    this.imageExtension,
    this.existingImageUrl,
  });

  @override
  List<Object?> get props => [id, name, imageBytes, imageExtension, existingImageUrl];
}
