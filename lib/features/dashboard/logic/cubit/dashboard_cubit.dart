import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/bookings/data/models/booking_model.dart';
import 'package:admin_dashboard/features/bookings/data/repositories/bookings_repository.dart';
import 'package:admin_dashboard/features/cities/data/repositories/cities_repository.dart';
import 'package:admin_dashboard/features/hotels/data/repositories/hotels_repository.dart';
import 'package:admin_dashboard/features/rooms/data/repositories/rooms_repository.dart';
import 'package:admin_dashboard/features/users/data/repositories/users_repository.dart';

// ─── States ──────────────────────────────────────────────────────────────────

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

/// ✅ Dashboard aggregates data from multiple repositories directly.
/// No UseCases layer needed — this is a read-only stats aggregator.
class DashboardCubit extends Cubit<DashboardState> {
  final CitiesRepository citiesRepository;
  final HotelsRepository hotelsRepository;
  final RoomsRepository roomsRepository;
  final UsersRepository usersRepository;
  final BookingsRepository bookingsRepository;

  DashboardCubit({
    required this.citiesRepository,
    required this.hotelsRepository,
    required this.roomsRepository,
    required this.usersRepository,
    required this.bookingsRepository,
  }) : super(const DashboardInitial());

  Future<void> loadStats() async {
    emit(const DashboardLoading());

    int cities = 0, hotels = 0, rooms = 0, users = 0;

    final citiesResult = await citiesRepository.getCities();
    citiesResult.fold((f) {}, (l) => cities = l.length);

    final hotelsResult = await hotelsRepository.getHotels();
    hotelsResult.fold((f) {}, (l) => hotels = l.length);

    final roomsResult = await roomsRepository.getRooms();
    roomsResult.fold((f) {}, (l) => rooms = l.length);

    final usersResult = await usersRepository.getUsers();
    usersResult.fold((f) {}, (l) => users = l.length);

    List<BookingModel> bookings = [];
    final bookingsResult = await bookingsRepository.getBookings();
    bookingsResult.fold((f) {}, (l) => bookings = l);

    final totalRevenue =
        bookings.fold<double>(0.0, (sum, b) => sum + b.totalAmount);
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
