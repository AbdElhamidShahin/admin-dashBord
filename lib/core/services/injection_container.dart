import 'package:get_it/get_it.dart';
import 'package:admin_dashboard/core/services/storage_service.dart';

// Auth
import 'package:admin_dashboard/features/auth/data/auth_datasource.dart';
import 'package:admin_dashboard/features/auth/data/auth_repository_impl.dart';
import 'package:admin_dashboard/features/auth/data/auth_repository.dart';
import 'package:admin_dashboard/features/auth/data/sign_in_usecase.dart';
import 'package:admin_dashboard/features/auth/data/sign_out_usecase.dart';
import 'package:admin_dashboard/features/auth/logic/auth_cubit.dart';

// Cities
import 'package:admin_dashboard/features/cities/data/cities_datasource.dart';
import 'package:admin_dashboard/features/cities/data/cities_repository_impl.dart';
import 'package:admin_dashboard/features/cities/data/cities_repository.dart';
import 'package:admin_dashboard/features/cities/data/cities_usecases.dart';
import 'package:admin_dashboard/features/cities/logic/cities_cubit.dart';

// Hotels
import 'package:admin_dashboard/features/hotels/data/hotels_datasource.dart';
import 'package:admin_dashboard/features/hotels/data/hotels_repository_impl.dart';
import 'package:admin_dashboard/features/hotels/data/hotels_repository.dart';
import 'package:admin_dashboard/features/hotels/data/hotels_usecases.dart';
import 'package:admin_dashboard/features/hotels/logic/hotels_cubit.dart';

// Rooms
import 'package:admin_dashboard/features/rooms/data/rooms_datasource.dart';
import 'package:admin_dashboard/features/rooms/data/rooms_repository_impl.dart';
import 'package:admin_dashboard/features/rooms/data/rooms_repository.dart';
import 'package:admin_dashboard/features/rooms/data/rooms_usecases.dart';
import 'package:admin_dashboard/features/rooms/logic/rooms_cubit.dart';

// Users
import 'package:admin_dashboard/features/users/data/users_datasource.dart';
import 'package:admin_dashboard/features/users/data/users_repository_impl.dart';
import 'package:admin_dashboard/features/users/data/users_repository.dart';
import 'package:admin_dashboard/features/users/data/users_usecases.dart';
import 'package:admin_dashboard/features/users/logic/users_cubit.dart';

// Bookings
import 'package:admin_dashboard/features/bookings/data/bookings_datasource.dart';
import 'package:admin_dashboard/features/bookings/data/bookings_repository_impl.dart' hide BookingsRemoteDatasourceImpl;
import 'package:admin_dashboard/features/bookings/data/bookings_repository.dart';
import 'package:admin_dashboard/features/bookings/data/bookings_usecases.dart';
import 'package:admin_dashboard/features/bookings/logic/bookings_cubit.dart';

// Dashboard
import 'package:admin_dashboard/features/dashboard/logic/dashboard_cubit.dart';

final sl = GetIt.instance;

void setupDependencies() {
  // ── Services ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => StorageService());

  // ── Auth ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDatasource>(() => AuthRemoteDatasourceImpl());
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => SignOutUseCase(sl()));
  sl.registerFactory(() => AuthCubit(signInUseCase: sl(), signOutUseCase: sl()));

  // ── Cities ────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<CitiesRemoteDatasource>(() => CitiesRemoteDatasourceImpl());
  sl.registerLazySingleton<CitiesRepository>(() => CitiesRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => GetCitiesUseCase(sl()));
  sl.registerLazySingleton(() => CreateCityUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCityUseCase(sl()));
  sl.registerLazySingleton(() => DeleteCityUseCase(sl()));
  sl.registerFactory(() => CitiesCubit(
    getCitiesUseCase: sl(), createCityUseCase: sl(),
    updateCityUseCase: sl(), deleteCityUseCase: sl(),
  ));

  // ── Hotels ────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<HotelsRepository>(() => HotelsRepository(sl()));

  sl.registerFactory(() => HotelsCubit(sl()));

  // ── Rooms ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<RoomsRemoteDatasource>(() => RoomsRemoteDatasourceImpl());
  sl.registerLazySingleton<RoomsRepository>(() => RoomsRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => GetRoomsUseCase(sl()));
  sl.registerLazySingleton(() => CreateRoomUseCase(sl()));
  sl.registerLazySingleton(() => UpdateRoomUseCase(sl()));
  sl.registerLazySingleton(() => DeleteRoomUseCase(sl()));
  sl.registerFactory(() => RoomsCubit(
    getRoomsUseCase: sl(), createRoomUseCase: sl(),
    updateRoomUseCase: sl(), deleteRoomUseCase: sl(),
  ));

  // ── Users ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<UsersRemoteDatasource>(() => UsersRemoteDatasourceImpl());
  sl.registerLazySingleton<UsersRepository>(() => UsersRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetUsersUseCase(sl()));
  sl.registerLazySingleton(() => DeleteUserUseCase(sl()));
  sl.registerFactory(() => UsersCubit(
    getUsersUseCase: sl(), deleteUserUseCase: sl(),
  ));

  // ── Bookings ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<BookingsRemoteDatasource>(() => BookingsRemoteDatasourceImpl());
  sl.registerLazySingleton<BookingsRepository>(() => BookingsRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetBookingsUseCase(sl()));
  sl.registerLazySingleton(() => DeleteBookingUseCase(sl()));
  sl.registerFactory(() => BookingsCubit(
    getBookingsUseCase: sl(), deleteBookingUseCase: sl(),
  ));

  // ── Dashboard ─────────────────────────────────────────────────────────────
  sl.registerFactory(() => DashboardCubit(
    getCitiesUseCase: sl(),
    hotelsRepository: sl(),
    getRoomsUseCase: sl(),
    getUsersUseCase: sl(),
    getBookingsUseCase: sl(),
  ));
}
