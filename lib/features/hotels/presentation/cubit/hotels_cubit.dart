import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/hotel.dart';
import '../../domain/usecases/get_hotels_usecase.dart';
import 'hotels_state.dart';

class HotelsCubit extends Cubit<HotelsState> {
  final GetHotelsUseCase getHotelsUseCase;
  final CreateHotelUseCase createHotelUseCase;
  final UpdateHotelUseCase updateHotelUseCase;
  final DeleteHotelUseCase deleteHotelUseCase;

  HotelsCubit({
    required this.getHotelsUseCase,
    required this.createHotelUseCase,
    required this.updateHotelUseCase,
    required this.deleteHotelUseCase,
  }) : super(const HotelsInitial());

  List<Hotel> get _currentHotels {
    final s = state;
    if (s is HotelsLoaded) return s.hotels;
    if (s is HotelActionLoading) return s.hotels;
    if (s is HotelActionSuccess) return s.hotels;
    if (s is HotelActionError) return s.hotels;
    return [];
  }

  Future<void> loadHotels({String? cityId}) async {
    emit(const HotelsLoading());
    final result = await getHotelsUseCase(GetHotelsParams(cityId: cityId));
    result.fold(
      (failure) => emit(HotelsError(failure.message)),
      (hotels) => emit(HotelsLoaded(hotels)),
    );
  }

  Future<void> createHotel({
    required String cityId,
    required String name,
    String? description,
    String? address,
    double? lat,
    double? lng,
    String? category,
    String? cancellationPolicy,
    double? priceStartsFrom,
    List<Uint8List>? imageBytesList,
    List<String>? imageExtensions,
  }) async {
    final hotels = List<Hotel>.from(_currentHotels);
    emit(HotelActionLoading(hotels));
    final result = await createHotelUseCase(CreateHotelParams(
      cityId: cityId,
      name: name,
      description: description,
      address: address,
      lat: lat,
      lng: lng,
      category: category,
      cancellationPolicy: cancellationPolicy,
      priceStartsFrom: priceStartsFrom,
      imageBytesList: imageBytesList,
      imageExtensions: imageExtensions,
    ));
    result.fold(
      (failure) => emit(HotelActionError(hotels, failure.message)),
      (hotel) => emit(HotelActionSuccess([hotel, ...hotels], 'Hotel created successfully')),
    );
  }

  Future<void> updateHotel({
    required String id,
    required String cityId,
    required String name,
    String? description,
    String? address,
    double? lat,
    double? lng,
    String? category,
    String? cancellationPolicy,
    double? priceStartsFrom,
    List<Uint8List>? newImageBytesList,
    List<String>? newImageExtensions,
    List<String>? existingImages,
  }) async {
    final hotels = List<Hotel>.from(_currentHotels);
    emit(HotelActionLoading(hotels));
    final result = await updateHotelUseCase(UpdateHotelParams(
      id: id,
      cityId: cityId,
      name: name,
      description: description,
      address: address,
      lat: lat,
      lng: lng,
      category: category,
      cancellationPolicy: cancellationPolicy,
      priceStartsFrom: priceStartsFrom,
      newImageBytesList: newImageBytesList,
      newImageExtensions: newImageExtensions,
      existingImages: existingImages,
    ));
    result.fold(
      (failure) => emit(HotelActionError(hotels, failure.message)),
      (updated) {
        final list = hotels.map((h) => h.id == id ? updated : h).toList();
        emit(HotelActionSuccess(list, 'Hotel updated successfully'));
      },
    );
  }

  Future<void> deleteHotel(String id) async {
    final hotels = List<Hotel>.from(_currentHotels);
    emit(HotelActionLoading(hotels));
    final result = await deleteHotelUseCase(id);
    result.fold(
      (failure) => emit(HotelActionError(hotels, failure.message)),
      (_) {
        final list = hotels.where((h) => h.id != id).toList();
        emit(HotelActionSuccess(list, 'Hotel deleted successfully'));
      },
    );
  }
}
