import 'package:get_it/get_it.dart';
import 'package:admin_dashboard/core/services/storage_service.dart';

// ── Auth ──────────────────────────────────────────────────────────────────────
import 'package:admin_dashboard/features/auth/data/services/auth_service.dart';
import 'package:admin_dashboard/features/auth/data/repositories/auth_repository.dart';
import 'package:admin_dashboard/features/auth/data/repositories_impl/auth_repository_impl.dart';
import 'package:admin_dashboard/features/auth/logic/cubit/auth_cubit.dart';

// ── Cities ────────────────────────────────────────────────────────────────────
import 'package:admin_dashboard/features/cities/data/services/cities_service.dart';
import 'package:admin_dashboard/features/cities/data/repositories/cities_repository.dart';
import 'package:admin_dashboard/features/cities/data/repositories_impl/cities_repository_impl.dart';
import 'package:admin_dashboard/features/cities/logic/cubit/cities_cubit.dart';

// ── Hotels ────────────────────────────────────────────────────────────────────
import 'package:admin_dashboard/features/hotels/data/services/hotels_service.dart';
import 'package:admin_dashboard/features/hotels/data/repositories/hotels_repository.dart';
import 'package:admin_dashboard/features/hotels/data/repositories_impl/hotels_repository_impl.dart';
import 'package:admin_dashboard/features/hotels/logic/cubit/hotels_cubit.dart';

// ── Rooms ─────────────────────────────────────────────────────────────────────
import 'package:admin_dashboard/features/rooms/data/services/rooms_service.dart';
import 'package:admin_dashboard/features/rooms/data/repositories/rooms_repository.dart';
import 'package:admin_dashboard/features/rooms/data/repositories_impl/rooms_repository_impl.dart';
import 'package:admin_dashboard/features/rooms/logic/cubit/rooms_cubit.dart';

// ── Users ─────────────────────────────────────────────────────────────────────
import 'package:admin_dashboard/features/users/data/services/users_service.dart';
import 'package:admin_dashboard/features/users/data/repositories/users_repository.dart';
import 'package:admin_dashboard/features/users/data/repositories_impl/users_repository_impl.dart';
import 'package:admin_dashboard/features/users/logic/cubit/users_cubit.dart';

// ── Bookings ──────────────────────────────────────────────────────────────────
import 'package:admin_dashboard/features/bookings/data/services/bookings_service.dart';
import 'package:admin_dashboard/features/bookings/data/repositories/bookings_repository.dart';
import 'package:admin_dashboard/features/bookings/data/repositories_impl/bookings_repository_impl.dart';
import 'package:admin_dashboard/features/bookings/logic/cubit/bookings_cubit.dart';

// ── Dashboard ─────────────────────────────────────────────────────────────────
import 'package:admin_dashboard/features/dashboard/logic/cubit/dashboard_cubit.dart';

final sl = GetIt.instance;

/// Flow: Service → Repository → RepositoryImpl → Cubit → UI
/// ✅ No UseCases — removed as unnecessary abstraction layer.
void setupDependencies() {
  // ── Shared Services ───────────────────────────────────────────────────────
  sl.registerLazySingleton(() => StorageService());

  // ── Auth ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => AuthService());
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerFactory(() => AuthCubit(sl()));

  // ── Cities ────────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => CitiesService());
  sl.registerLazySingleton<CitiesRepository>(() => CitiesRepositoryImpl(sl(), sl()));
  sl.registerFactory(() => CitiesCubit(sl()));

  // ── Hotels ────────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => HotelsService());
  sl.registerLazySingleton<HotelsRepository>(() => HotelsRepositoryImpl(sl(), sl()));
  sl.registerFactory(() => HotelsCubit(sl()));

  // ── Rooms ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => RoomsService());
  sl.registerLazySingleton<RoomsRepository>(() => RoomsRepositoryImpl(sl(), sl()));
  sl.registerFactory(() => RoomsCubit(sl()));

  // ── Users ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => UsersService());
  sl.registerLazySingleton<UsersRepository>(() => UsersRepositoryImpl(sl()));
  sl.registerFactory(() => UsersCubit(sl()));

  // ── Bookings ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => BookingsService());
  sl.registerLazySingleton<BookingsRepository>(() => BookingsRepositoryImpl(sl()));
  sl.registerFactory(() => BookingsCubit(sl()));

  // ── Dashboard ─────────────────────────────────────────────────────────────
  sl.registerFactory(() => DashboardCubit(
        citiesRepository: sl(),
        hotelsRepository: sl(),
        roomsRepository: sl(),
        usersRepository: sl(),
        bookingsRepository: sl(),
      ));
}
