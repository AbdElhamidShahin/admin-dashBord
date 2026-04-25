import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/rooms/data/room.dart';
import '../data/rooms_usecases.dart';
import 'rooms_state.dart';

class RoomsCubit extends Cubit<RoomsState> {
  final GetRoomsUseCase getRoomsUseCase;
  final CreateRoomUseCase createRoomUseCase;
  final UpdateRoomUseCase updateRoomUseCase;
  final DeleteRoomUseCase deleteRoomUseCase;

  RoomsCubit({
    required this.getRoomsUseCase,
    required this.createRoomUseCase,
    required this.updateRoomUseCase,
    required this.deleteRoomUseCase,
  }) : super(const RoomsInitial());

  List<Room> get _currentRooms {
    final s = state;
    if (s is RoomsLoaded) return s.rooms;
    if (s is RoomActionLoading) return s.rooms;
    if (s is RoomActionSuccess) return s.rooms;
    if (s is RoomActionError) return s.rooms;
    return [];
  }

  Future<void> loadRooms({String? hotelId}) async {
    emit(const RoomsLoading());
    final result = await getRoomsUseCase(GetRoomsParams(hotelId: hotelId));
    result.fold(
      (failure) => emit(RoomsError(failure.message)),
      (rooms) => emit(RoomsLoaded(rooms)),
    );
  }

  Future<void> createRoom({
    required String hotelId,
    required String name,
    required int capacity,
    String? bedType,
    int? area,
    double? price,
    double? discountPrice,
    String? vrUrl,
    Map<String, dynamic>? facilities,
    Uint8List? mainImageBytes,
    String? mainImageExtension,
    List<Uint8List>? galleryBytesList,
    List<String>? galleryExtensions,
  }) async {
    final rooms = List<Room>.from(_currentRooms);
    emit(RoomActionLoading(rooms));
    final result = await createRoomUseCase(CreateRoomParams(
      hotelId: hotelId,
      name: name,
      capacity: capacity,
      bedType: bedType,
      area: area,
      price: price,
      discountPrice: discountPrice,
      vrUrl: vrUrl,
      facilities: facilities,
      mainImageBytes: mainImageBytes,
      mainImageExtension: mainImageExtension,
      galleryBytesList: galleryBytesList,
      galleryExtensions: galleryExtensions,
    ));
    result.fold(
      (failure) => emit(RoomActionError(rooms, failure.message)),
      (room) => emit(RoomActionSuccess([room, ...rooms], 'Room created successfully')),
    );
  }

  Future<void> updateRoom({
    required String id,
    required String hotelId,
    required String name,
    required int capacity,
    String? bedType,
    int? area,
    double? price,
    double? discountPrice,
    String? vrUrl,
    Map<String, dynamic>? facilities,
    bool? isAvailable,
    Uint8List? mainImageBytes,
    String? mainImageExtension,
    String? existingMainImage,
    List<Uint8List>? newGalleryBytesList,
    List<String>? newGalleryExtensions,
    List<String>? existingGallery,
  }) async {
    final rooms = List<Room>.from(_currentRooms);
    emit(RoomActionLoading(rooms));
    final result = await updateRoomUseCase(UpdateRoomParams(
      id: id,
      hotelId: hotelId,
      name: name,
      capacity: capacity,
      bedType: bedType,
      area: area,
      price: price,
      discountPrice: discountPrice,
      vrUrl: vrUrl,
      facilities: facilities,
      isAvailable: isAvailable,
      mainImageBytes: mainImageBytes,
      mainImageExtension: mainImageExtension,
      existingMainImage: existingMainImage,
      newGalleryBytesList: newGalleryBytesList,
      newGalleryExtensions: newGalleryExtensions,
      existingGallery: existingGallery,
    ));
    result.fold(
      (failure) => emit(RoomActionError(rooms, failure.message)),
      (updated) {
        final list = rooms.map((r) => r.id == id ? updated : r).toList();
        emit(RoomActionSuccess(list, 'Room updated successfully'));
      },
    );
  }

  Future<void> deleteRoom(String id) async {
    final rooms = List<Room>.from(_currentRooms);
    emit(RoomActionLoading(rooms));
    final result = await deleteRoomUseCase(id);
    result.fold(
      (failure) => emit(RoomActionError(rooms, failure.message)),
      (_) {
        final list = rooms.where((r) => r.id != id).toList();
        emit(RoomActionSuccess(list, 'Room deleted successfully'));
      },
    );
  }
}
