import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/hotels/data/models/hotel.dart';
import 'package:admin_dashboard/features/hotels/data/repositories/hotels_repository.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class HotelsState extends Equatable {
  const HotelsState();
  @override
  List<Object?> get props => [];
}

class HotelsInitial extends HotelsState {
  const HotelsInitial();
}

class HotelsLoading extends HotelsState {
  const HotelsLoading();
}

class HotelsLoaded extends HotelsState {
  final List<Hotel> hotels;
  const HotelsLoaded(this.hotels);
  @override
  List<Object> get props => [hotels];
}

class HotelsError extends HotelsState {
  final String message;
  const HotelsError(this.message);
  @override
  List<Object> get props => [message];
}

class HotelActionLoading extends HotelsState {
  final List<Hotel> hotels;
  const HotelActionLoading(this.hotels);
  @override
  List<Object> get props => [hotels];
}

class HotelActionSuccess extends HotelsState {
  final List<Hotel> hotels;
  final String message;
  const HotelActionSuccess(this.hotels, this.message);
  @override
  List<Object> get props => [hotels, message];
}

class HotelActionError extends HotelsState {
  final List<Hotel> hotels;
  final String message;
  const HotelActionError(this.hotels, this.message);
  @override
  List<Object> get props => [hotels, message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class HotelsCubit extends Cubit<HotelsState> {
  final HotelsRepository repository;

  HotelsCubit(this.repository) : super(const HotelsInitial());

  List<Hotel> get _current {
    final s = state;
    if (s is HotelsLoaded) return s.hotels;
    if (s is HotelActionLoading) return s.hotels;
    if (s is HotelActionSuccess) return s.hotels;
    if (s is HotelActionError) return s.hotels;
    return [];
  }

  Future<void> loadHotels({String? cityId}) async {
    emit(const HotelsLoading());
    final result = await repository.getHotels(cityId: cityId);
    result.fold(
      (f) => emit(HotelsError(f.message)),
      (hotels) => emit(HotelsLoaded(hotels)),
    );
  }

  Future<void> saveHotel({
    required Hotel hotel,
    List<Uint8List>? imageBytesList,
    List<String>? imageExtensions,
    bool isUpdate = false,
  }) async {
    final hotels = List<Hotel>.from(_current);
    emit(HotelActionLoading(hotels));
    final result = await repository.saveHotel(
      hotel: hotel,
      imageBytesList: imageBytesList,
      imageExtensions: imageExtensions,
      isUpdate: isUpdate,
    );
    result.fold(
      (f) => emit(HotelActionError(hotels, f.message)),
      (saved) {
        final updated = isUpdate
            ? hotels.map((h) => h.id == saved.id ? saved : h).toList()
            : [saved, ...hotels];
        emit(HotelActionSuccess(
            updated, isUpdate ? 'تم التعديل بنجاح' : 'تمت الإضافة بنجاح'));
      },
    );
  }

  Future<void> deleteHotel(String id) async {
    final hotels = List<Hotel>.from(_current);
    emit(HotelActionLoading(hotels));
    final result = await repository.deleteHotel(id);
    result.fold(
      (f) => emit(HotelActionError(hotels, f.message)),
      (_) => emit(HotelActionSuccess(
          hotels.where((h) => h.id != id).toList(), 'تم الحذف بنجاح')),
    );
  }
}
