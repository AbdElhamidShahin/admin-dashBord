import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../cities/domain/usecases/get_cities_usecase.dart';
import '../../../hotels/domain/usecases/get_hotels_usecase.dart';
import '../../../rooms/domain/usecases/get_rooms_usecase.dart';
import '../../../../core/utils/usecase.dart';

// ─── State ──────────────────────────────────────────────────────────────────

abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final int citiesCount;
  final int hotelsCount;
  final int roomsCount;

  const DashboardLoaded({
    required this.citiesCount,
    required this.hotelsCount,
    required this.roomsCount,
  });

  @override
  List<Object> get props => [citiesCount, hotelsCount, roomsCount];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
  @override
  List<Object> get props => [message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class DashboardCubit extends Cubit<DashboardState> {
  final GetCitiesUseCase getCitiesUseCase;
  final GetHotelsUseCase getHotelsUseCase;
  final GetRoomsUseCase getRoomsUseCase;

  DashboardCubit({
    required this.getCitiesUseCase,
    required this.getHotelsUseCase,
    required this.getRoomsUseCase,
  }) : super(const DashboardInitial());

  Future<void> loadStats() async {
    emit(const DashboardLoading());

    int cities = 0, hotels = 0, rooms = 0;
    String? errorMsg;

    final citiesResult = await getCitiesUseCase(const NoParams());
    citiesResult.fold(
      (f) => errorMsg = f.message,
      (list) => cities = list.length,
    );

    final hotelsResult = await getHotelsUseCase(const GetHotelsParams());
    hotelsResult.fold(
      (f) => errorMsg ??= f.message,
      (list) => hotels = list.length,
    );

    final roomsResult = await getRoomsUseCase(const GetRoomsParams());
    roomsResult.fold(
      (f) => errorMsg ??= f.message,
      (list) => rooms = list.length,
    );

    if (cities == 0 && hotels == 0 && rooms == 0 && errorMsg != null) {
      emit(DashboardError(errorMsg!));
    } else {
      emit(
        DashboardLoaded(
          citiesCount: cities,
          hotelsCount: hotels,
          roomsCount: rooms,
        ),
      );
    }
  }
}
