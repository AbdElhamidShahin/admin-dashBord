import 'package:get_it/get_it.dart';
import '../services/storage_service.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in_usecase.dart';
import '../../features/auth/domain/usecases/sign_out_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/cities/data/datasources/cities_remote_datasource.dart';
import '../../features/cities/data/repositories/cities_repository_impl.dart';
import '../../features/cities/domain/repositories/cities_repository.dart';
import '../../features/cities/domain/usecases/get_cities_usecase.dart';
import '../../features/cities/presentation/cubit/cities_cubit.dart';
import '../../features/hotels/data/datasources/hotels_remote_datasource.dart';
import '../../features/hotels/data/repositories/hotels_repository_impl.dart';
import '../../features/hotels/domain/repositories/hotels_repository.dart';
import '../../features/hotels/domain/usecases/get_hotels_usecase.dart';
import '../../features/hotels/presentation/cubit/hotels_cubit.dart';
import '../../features/rooms/data/datasources/rooms_remote_datasource.dart';
import '../../features/rooms/data/repositories/rooms_repository_impl.dart';
import '../../features/rooms/domain/repositories/rooms_repository.dart';
import '../../features/rooms/domain/usecases/get_rooms_usecase.dart';
import '../../features/rooms/presentation/cubit/rooms_cubit.dart';
import '../../features/users/data/datasources/users_remote_datasource.dart';
import '../../features/users/data/repositories/users_repository_impl.dart';
import '../../features/users/domain/repositories/users_repository.dart';
import '../../features/users/domain/usecases/users_usecases.dart';
import '../../features/users/presentation/cubit/users_cubit.dart';
import '../../features/bookings/data/datasources/bookings_remote_datasource.dart';
import '../../features/bookings/data/repositories/bookings_repository_impl.dart';
import '../../features/bookings/domain/repositories/bookings_repository.dart';
import '../../features/bookings/domain/usecases/bookings_usecases.dart';
import '../../features/bookings/presentation/cubit/bookings_cubit.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';

final sl = GetIt.instance;

void setupDependencies() {
  // Services
  sl.registerLazySingleton(() => StorageService());

  // Auth
  sl.registerLazySingleton<AuthRemoteDatasource>(
      () => AuthRemoteDatasourceImpl());
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => SignOutUseCase(sl()));
  sl.registerFactory(
      () => AuthCubit(signInUseCase: sl(), signOutUseCase: sl()));

  // Cities
  sl.registerLazySingleton<CitiesRemoteDatasource>(
      () => CitiesRemoteDatasourceImpl());
  sl.registerLazySingleton<CitiesRepository>(
      () => CitiesRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => GetCitiesUseCase(sl()));
  sl.registerLazySingleton(() => CreateCityUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCityUseCase(sl()));
  sl.registerLazySingleton(() => DeleteCityUseCase(sl()));
  sl.registerFactory(() => CitiesCubit(
        getCitiesUseCase: sl(),
        createCityUseCase: sl(),
        updateCityUseCase: sl(),
        deleteCityUseCase: sl(),
      ));

  // Hotels
  sl.registerLazySingleton<HotelsRemoteDatasource>(
      () => HotelsRemoteDatasourceImpl());
  sl.registerLazySingleton<HotelsRepository>(
      () => HotelsRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => GetHotelsUseCase(sl()));
  sl.registerLazySingleton(() => CreateHotelUseCase(sl()));
  sl.registerLazySingleton(() => UpdateHotelUseCase(sl()));
  sl.registerLazySingleton(() => DeleteHotelUseCase(sl()));
  sl.registerFactory(() => HotelsCubit(
        getHotelsUseCase: sl(),
        createHotelUseCase: sl(),
        updateHotelUseCase: sl(),
        deleteHotelUseCase: sl(),
      ));

  // Rooms
  sl.registerLazySingleton<RoomsRemoteDatasource>(
      () => RoomsRemoteDatasourceImpl());
  sl.registerLazySingleton<RoomsRepository>(
      () => RoomsRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => GetRoomsUseCase(sl()));
  sl.registerLazySingleton(() => CreateRoomUseCase(sl()));
  sl.registerLazySingleton(() => UpdateRoomUseCase(sl()));
  sl.registerLazySingleton(() => DeleteRoomUseCase(sl()));
  sl.registerFactory(() => RoomsCubit(
        getRoomsUseCase: sl(),
        createRoomUseCase: sl(),
        updateRoomUseCase: sl(),
        deleteRoomUseCase: sl(),
      ));

  // Users
  sl.registerLazySingleton<UsersRemoteDatasource>(
      () => UsersRemoteDatasourceImpl());
  sl.registerLazySingleton<UsersRepository>(
      () => UsersRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetUsersUseCase(sl()));
  sl.registerLazySingleton(() => DeleteUserUseCase(sl()));
  sl.registerFactory(() => UsersCubit(
        getUsersUseCase: sl(),
        deleteUserUseCase: sl(),
      ));

  // Bookings
  sl.registerLazySingleton<BookingsRemoteDatasource>(
      () => BookingsRemoteDatasourceImpl());
  sl.registerLazySingleton<BookingsRepository>(
      () => BookingsRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetBookingsUseCase(sl()));
  sl.registerLazySingleton(() => DeleteBookingUseCase(sl()));
  sl.registerFactory(() => BookingsCubit(
        getBookingsUseCase: sl(),
        deleteBookingUseCase: sl(),
      ));

  // Dashboard
  sl.registerFactory(() => DashboardCubit(
        getCitiesUseCase: sl(),
        getHotelsUseCase: sl(),
        getRoomsUseCase: sl(),
        getUsersUseCase: sl(),
        getBookingsUseCase: sl(),
      ));
}
