import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/bookings/data/booking.dart';
import 'package:admin_dashboard/features/bookings/data/bookings_usecases.dart';
import 'package:admin_dashboard/core/utils/usecase.dart';

import '../data/booking_model.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class BookingsState extends Equatable {
  const BookingsState();
  @override
  List<Object?> get props => [];
}

class BookingsInitial extends BookingsState {
  const BookingsInitial();
}

class BookingsLoading extends BookingsState {
  const BookingsLoading();
}

class BookingsLoaded extends BookingsState {
  final List<BookingModel> bookings;
  const BookingsLoaded(this.bookings);
  @override
  List<Object> get props => [bookings];
}

class BookingsError extends BookingsState {
  final String message;
  const BookingsError(this.message);
  @override
  List<Object> get props => [message];
}

class BookingActionLoading extends BookingsState {
  final List<BookingModel> bookings;
  const BookingActionLoading(this.bookings);
  @override
  List<Object> get props => [bookings];
}

class BookingActionSuccess extends BookingsState {
  final List<BookingModel> bookings;
  final String message;
  const BookingActionSuccess(this.bookings, this.message);
  @override
  List<Object> get props => [bookings, message];
}

class BookingActionError extends BookingsState {
  final List<BookingModel> bookings;
  final String message;
  const BookingActionError(this.bookings, this.message);
  @override
  List<Object> get props => [bookings, message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class BookingsCubit extends Cubit<BookingsState> {
  final GetBookingsUseCase getBookingsUseCase;
  final DeleteBookingUseCase deleteBookingUseCase;

  BookingsCubit({
    required this.getBookingsUseCase,
    required this.deleteBookingUseCase,
  }) : super(const BookingsInitial());

  List<BookingModel> get _current {
    final s = state;
    if (s is BookingsLoaded) return s.bookings;
    if (s is BookingActionLoading) return s.bookings;
    if (s is BookingActionSuccess) return s.bookings;
    if (s is BookingActionError) return s.bookings;
    return [];
  }

  Future<void> loadBookings() async {
    emit(const BookingsLoading());
    final result = await getBookingsUseCase(const NoParams());
    result.fold(
      (f) => emit(BookingsError(f.message)),
      (bookings) => emit(BookingsLoaded(bookings)),
    );
  }

  Future<void> deleteBooking(String id) async {
    final bookings = List<BookingModel>.from(_current);
    emit(BookingActionLoading(bookings));
    final result = await deleteBookingUseCase(id);
    result.fold(
      (f) => emit(BookingActionError(bookings, f.message)),
      (_) {
        final updated = bookings.where((b) => b.id != id).toList();
        emit(BookingActionSuccess(updated, 'Booking deleted'));
      },
    );
  }
}
