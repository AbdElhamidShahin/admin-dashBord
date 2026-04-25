import 'package:equatable/equatable.dart';
import 'package:admin_dashboard/features/rooms/data/room.dart';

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
