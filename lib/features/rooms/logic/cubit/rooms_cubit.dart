import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/rooms/data/models/room.dart';
import 'package:admin_dashboard/features/rooms/data/repositories/rooms_repository.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class RoomsState extends Equatable {
  const RoomsState();
  @override
  List<Object?> get props => [];
}

class RoomsInitial extends RoomsState {
  const RoomsInitial();
}

class RoomsLoading extends RoomsState {
  const RoomsLoading();
}

class RoomsLoaded extends RoomsState {
  final List<Room> rooms;
  const RoomsLoaded(this.rooms);
  @override
  List<Object> get props => [rooms];
}

class RoomsError extends RoomsState {
  final String message;
  const RoomsError(this.message);
  @override
  List<Object> get props => [message];
}

class RoomActionLoading extends RoomsState {
  final List<Room> rooms;
  const RoomActionLoading(this.rooms);
  @override
  List<Object> get props => [rooms];
}

class RoomActionSuccess extends RoomsState {
  final List<Room> rooms;
  final String message;
  const RoomActionSuccess(this.rooms, this.message);
  @override
  List<Object> get props => [rooms, message];
}

class RoomActionError extends RoomsState {
  final List<Room> rooms;
  final String message;
  const RoomActionError(this.rooms, this.message);
  @override
  List<Object> get props => [rooms, message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class RoomsCubit extends Cubit<RoomsState> {
  final RoomsRepository repository;

  RoomsCubit(this.repository) : super(const RoomsInitial());

  List<Room> get _current {
    final s = state;
    if (s is RoomsLoaded) return s.rooms;
    if (s is RoomActionLoading) return s.rooms;
    if (s is RoomActionSuccess) return s.rooms;
    if (s is RoomActionError) return s.rooms;
    return [];
  }

  Future<void> loadRooms({String? hotelId}) async {
    emit(const RoomsLoading());
    final result = await repository.getRooms(hotelId: hotelId);
    result.fold(
      (f) => emit(RoomsError(f.message)),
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
    final rooms = List<Room>.from(_current);
    emit(RoomActionLoading(rooms));
    final result = await repository.createRoom(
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
    );
    result.fold(
      (f) => emit(RoomActionError(rooms, f.message)),
      (room) => emit(RoomActionSuccess([room, ...rooms], 'تم إضافة الغرفة بنجاح')),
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
    final rooms = List<Room>.from(_current);
    emit(RoomActionLoading(rooms));
    final result = await repository.updateRoom(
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
    );
    result.fold(
      (f) => emit(RoomActionError(rooms, f.message)),
      (updated) {
        final list = rooms.map((r) => r.id == id ? updated : r).toList();
        emit(RoomActionSuccess(list, 'تم تعديل الغرفة بنجاح'));
      },
    );
  }

  Future<void> deleteRoom(String id) async {
    final rooms = List<Room>.from(_current);
    emit(RoomActionLoading(rooms));
    final result = await repository.deleteRoom(id);
    result.fold(
      (f) => emit(RoomActionError(rooms, f.message)),
      (_) => emit(RoomActionSuccess(
          rooms.where((r) => r.id != id).toList(), 'تم حذف الغرفة بنجاح')),
    );
  }
}
