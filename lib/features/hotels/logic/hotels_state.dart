import 'package:equatable/equatable.dart';
import 'package:admin_dashboard/features/hotels/data/hotel.dart';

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
