import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/hotel.dart';
import '../data/hotels_repository.dart';
import 'hotels_state.dart';

class HotelsCubit extends Cubit<HotelsState> {
  final HotelsRepository repository;

  HotelsCubit(this.repository) : super(const HotelsInitial());

  Future<void> loadHotels({String? cityId}) async {
    emit(const HotelsLoading());
    final result = await repository.getHotels(cityId: cityId);
    result.fold((f) => emit(HotelsError(f.message)), (hotels) => emit(HotelsLoaded(hotels)));
  }

  Future<void> saveHotel({required Hotel hotel, List<Uint8List>? imageBytesList, List<String>? imageExtensions, bool isUpdate = false}) async {
    final currentHotels = state is HotelsLoaded ? (state as HotelsLoaded).hotels : <Hotel>[];
    emit(HotelActionLoading(currentHotels));

    final result = await repository.saveHotel(
      hotel: hotel,
      imageBytesList: imageBytesList,
      imageExtensions: imageExtensions,
      isUpdate: isUpdate,
    );

    result.fold(
          (f) => emit(HotelActionError(currentHotels, f.message)),
          (savedHotel) {
        final updatedList = isUpdate
            ? currentHotels.map((h) => h.id == savedHotel.id ? savedHotel : h).toList()
            : [savedHotel, ...currentHotels];
        emit(HotelActionSuccess(updatedList, isUpdate ? 'تم التعديل بنجاح' : 'تمت الإضافة بنجاح'));
      },
    );
  }

  Future<void> deleteHotel(String id) async {
    final currentHotels = state is HotelsLoaded ? (state as HotelsLoaded).hotels : <Hotel>[];
    emit(HotelActionLoading(currentHotels));

    final result = await repository.deleteHotel(id);
    result.fold(
          (f) => emit(HotelActionError(currentHotels, f.message)),
          (_) => emit(HotelActionSuccess(currentHotels.where((h) => h.id != id).toList(), 'تم الحذف بنجاح')),
    );
  }
}