import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/hotel.dart';
import '../repositories/hotels_repository.dart';

class GetHotelsUseCase extends UseCase<List<Hotel>, GetHotelsParams> {
  final HotelsRepository repository;
  GetHotelsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Hotel>>> call(GetHotelsParams params) =>
      repository.getHotels(cityId: params.cityId);
}

class CreateHotelUseCase extends UseCase<Hotel, CreateHotelParams> {
  final HotelsRepository repository;
  CreateHotelUseCase(this.repository);

  @override
  Future<Either<Failure, Hotel>> call(CreateHotelParams params) =>
      repository.createHotel(
        cityId: params.cityId,
        name: params.name,
        description: params.description,
        address: params.address,
        lat: params.lat,
        lng: params.lng,
        category: params.category,
        cancellationPolicy: params.cancellationPolicy,
        priceStartsFrom: params.priceStartsFrom,
        imageBytesList: params.imageBytesList,
        imageExtensions: params.imageExtensions,
      );
}

class UpdateHotelUseCase extends UseCase<Hotel, UpdateHotelParams> {
  final HotelsRepository repository;
  UpdateHotelUseCase(this.repository);

  @override
  Future<Either<Failure, Hotel>> call(UpdateHotelParams params) =>
      repository.updateHotel(
        id: params.id,
        cityId: params.cityId,
        name: params.name,
        description: params.description,
        address: params.address,
        lat: params.lat,
        lng: params.lng,
        category: params.category,
        cancellationPolicy: params.cancellationPolicy,
        priceStartsFrom: params.priceStartsFrom,
        newImageBytesList: params.newImageBytesList,
        newImageExtensions: params.newImageExtensions,
        existingImages: params.existingImages,
      );
}

class DeleteHotelUseCase extends UseCase<void, String> {
  final HotelsRepository repository;
  DeleteHotelUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String id) => repository.deleteHotel(id);
}

class GetHotelsParams extends Equatable {
  final String? cityId;
  const GetHotelsParams({this.cityId});
  @override
  List<Object?> get props => [cityId];
}

class CreateHotelParams extends Equatable {
  final String cityId;
  final String name;
  final String? description;
  final String? address;
  final double? lat;
  final double? lng;
  final String? category;
  final String? cancellationPolicy;
  final double? priceStartsFrom;
  final List<Uint8List>? imageBytesList;
  final List<String>? imageExtensions;

  const CreateHotelParams({
    required this.cityId,
    required this.name,
    this.description,
    this.address,
    this.lat,
    this.lng,
    this.category,
    this.cancellationPolicy,
    this.priceStartsFrom,
    this.imageBytesList,
    this.imageExtensions,
  });

  @override
  List<Object?> get props => [cityId, name];
}

class UpdateHotelParams extends Equatable {
  final String id;
  final String cityId;
  final String name;
  final String? description;
  final String? address;
  final double? lat;
  final double? lng;
  final String? category;
  final String? cancellationPolicy;
  final double? priceStartsFrom;
  final List<Uint8List>? newImageBytesList;
  final List<String>? newImageExtensions;
  final List<String>? existingImages;

  const UpdateHotelParams({
    required this.id,
    required this.cityId,
    required this.name,
    this.description,
    this.address,
    this.lat,
    this.lng,
    this.category,
    this.cancellationPolicy,
    this.priceStartsFrom,
    this.newImageBytesList,
    this.newImageExtensions,
    this.existingImages,
  });

  @override
  List<Object?> get props => [id, cityId, name];
}
