import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/users/data/users_usecases.dart';
import 'package:admin_dashboard/features/bookings/data/bookings_usecases.dart';
import 'package:admin_dashboard/features/bookings/data/booking.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';

import '../../bookings/data/booking_model.dart';
import '../../cities/data/cities_usecases.dart';
import '../../hotels/data/hotels_repository.dart';
import '../../hotels/data/hotels_usecases.dart';
import '../../rooms/data/rooms_usecases.dart';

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
  final int usersCount;
  final int bookingsCount;
  final double totalRevenue;
  final int activeBookings;
  final List<BookingModel> recentBookings;

  const DashboardLoaded({
    required this.citiesCount,
    required this.hotelsCount,
    required this.roomsCount,
    required this.usersCount,
    required this.bookingsCount,
    required this.totalRevenue,
    required this.activeBookings,
    required this.recentBookings,
  });

  @override
  List<Object> get props => [
        citiesCount,
        hotelsCount,
        roomsCount,
        usersCount,
        bookingsCount,
        totalRevenue,
        activeBookings,
        recentBookings,
      ];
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
  final HotelsRepository hotelsRepository;
  final GetRoomsUseCase getRoomsUseCase;
  final GetUsersUseCase getUsersUseCase;
  final GetBookingsUseCase getBookingsUseCase;

  DashboardCubit({
    required this.getCitiesUseCase,
    required this.hotelsRepository,
    required this.getRoomsUseCase,
    required this.getUsersUseCase,
    required this.getBookingsUseCase,
  }) : super(const DashboardInitial());

  Future<void> loadStats() async {
    emit(const DashboardLoading());

    int cities = 0, hotels = 0, rooms = 0, users = 0;
    String? errorMsg;

    final citiesResult = await getCitiesUseCase(const NoParams());
    citiesResult.fold((f) => errorMsg = f.message, (l) => cities = l.length);

    final hotelsResult = await hotelsRepository.getHotels();
    hotelsResult.fold((f) => errorMsg ??= f.message, (l) => hotels = l.length);
    final roomsResult = await getRoomsUseCase(const GetRoomsParams());
    roomsResult.fold((f) => errorMsg ??= f.message, (l) => rooms = l.length);

    // Users & Bookings — graceful if tables don't exist yet
    final usersResult = await getUsersUseCase(const NoParams());
    usersResult.fold((_) {}, (l) => users = l.length);

    List<BookingModel> bookings = [];
    final bookingsResult = await getBookingsUseCase(const NoParams());
    bookingsResult.fold((_) {}, (l) => bookings = l);

    final totalRevenue = bookings.fold<double>(
        0.0, (sum, b) => sum + b.totalAmount);
    final activeBookings =
        bookings.where((b) => b.status == 'confirmed').length;
    final recentBookings = bookings.take(5).toList();

    emit(DashboardLoaded(
      citiesCount: cities,
      hotelsCount: hotels,
      roomsCount: rooms,
      usersCount: users,
      bookingsCount: bookings.length,
      totalRevenue: totalRevenue,
      activeBookings: activeBookings,
      recentBookings: recentBookings,
    ));
  }
}
