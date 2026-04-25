import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:admin_dashboard/core/utils/failures.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';
import 'package:admin_dashboard/features/rooms/data/room.dart';
import 'package:admin_dashboard/features/rooms/data/rooms_repository.dart';

class GetRoomsUseCase extends UseCase<List<Room>, GetRoomsParams> {
  final RoomsRepository repository;
  GetRoomsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Room>>> call(GetRoomsParams params) =>
      repository.getRooms(hotelId: params.hotelId);
}

class CreateRoomUseCase extends UseCase<Room, CreateRoomParams> {
  final RoomsRepository repository;
  CreateRoomUseCase(this.repository);

  @override
  Future<Either<Failure, Room>> call(CreateRoomParams params) =>
      repository.createRoom(
        hotelId: params.hotelId,
        name: params.name,
        capacity: params.capacity,
        bedType: params.bedType,
        area: params.area,
        price: params.price,
        discountPrice: params.discountPrice,
        vrUrl: params.vrUrl,
        facilities: params.facilities,
        mainImageBytes: params.mainImageBytes,
        mainImageExtension: params.mainImageExtension,
        galleryBytesList: params.galleryBytesList,
        galleryExtensions: params.galleryExtensions,
      );
}

class UpdateRoomUseCase extends UseCase<Room, UpdateRoomParams> {
  final RoomsRepository repository;
  UpdateRoomUseCase(this.repository);

  @override
  Future<Either<Failure, Room>> call(UpdateRoomParams params) =>
      repository.updateRoom(
        id: params.id,
        hotelId: params.hotelId,
        name: params.name,
        capacity: params.capacity,
        bedType: params.bedType,
        area: params.area,
        price: params.price,
        discountPrice: params.discountPrice,
        vrUrl: params.vrUrl,
        facilities: params.facilities,
        isAvailable: params.isAvailable,
        mainImageBytes: params.mainImageBytes,
        mainImageExtension: params.mainImageExtension,
        existingMainImage: params.existingMainImage,
        newGalleryBytesList: params.newGalleryBytesList,
        newGalleryExtensions: params.newGalleryExtensions,
        existingGallery: params.existingGallery,
      );
}

class DeleteRoomUseCase extends UseCase<void, String> {
  final RoomsRepository repository;
  DeleteRoomUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String id) => repository.deleteRoom(id);
}

class GetRoomsParams extends Equatable {
  final String? hotelId;
  const GetRoomsParams({this.hotelId});
  @override
  List<Object?> get props => [hotelId];
}

class CreateRoomParams extends Equatable {
  final String hotelId;
  final String name;
  final int capacity;
  final String? bedType;
  final int? area;
  final double? price;
  final double? discountPrice;
  final String? vrUrl;
  final Map<String, dynamic>? facilities;
  final Uint8List? mainImageBytes;
  final String? mainImageExtension;
  final List<Uint8List>? galleryBytesList;
  final List<String>? galleryExtensions;

  const CreateRoomParams({
    required this.hotelId,
    required this.name,
    required this.capacity,
    this.bedType,
    this.area,
    this.price,
    this.discountPrice,
    this.vrUrl,
    this.facilities,
    this.mainImageBytes,
    this.mainImageExtension,
    this.galleryBytesList,
    this.galleryExtensions,
  });

  @override
  List<Object?> get props => [hotelId, name, capacity];
}

class UpdateRoomParams extends Equatable {
  final String id;
  final String hotelId;
  final String name;
  final int capacity;
  final String? bedType;
  final int? area;
  final double? price;
  final double? discountPrice;
  final String? vrUrl;
  final Map<String, dynamic>? facilities;
  final bool? isAvailable;
  final Uint8List? mainImageBytes;
  final String? mainImageExtension;
  final String? existingMainImage;
  final List<Uint8List>? newGalleryBytesList;
  final List<String>? newGalleryExtensions;
  final List<String>? existingGallery;

  const UpdateRoomParams({
    required this.id,
    required this.hotelId,
    required this.name,
    required this.capacity,
    this.bedType,
    this.area,
    this.price,
    this.discountPrice,
    this.vrUrl,
    this.facilities,
    this.isAvailable,
    this.mainImageBytes,
    this.mainImageExtension,
    this.existingMainImage,
    this.newGalleryBytesList,
    this.newGalleryExtensions,
    this.existingGallery,
  });

  @override
  List<Object?> get props => [id, hotelId, name];
}
