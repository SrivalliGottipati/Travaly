import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../data/repositories/app_settings_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/booking_repository.dart';
import '../data/repositories/device_repository.dart';
import '../data/repositories/hotel_repository.dart';
import '../data/repositories/property_repository.dart';
import '../data/repositories/search_repository.dart';
import '../core/services/storage_service.dart';
import '../presentation/bloc/auth/auth_bloc.dart';
import '../presentation/bloc/property/property_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Register Dio
  sl.registerLazySingleton<Dio>(() => Dio());

  // Register ApiClient with Dio injected
  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl<Dio>()));

  // Register services
  sl.registerLazySingleton<StorageService>(() => StorageService());
  sl.registerLazySingleton<DeviceRepository>(() => DeviceRepository());
  // Register repositories
  sl.registerLazySingleton<AuthRepository>(() => AuthRepository());
  sl.registerLazySingleton<HotelRepository>(() => HotelRepository());
  sl.registerLazySingleton<SearchRepository>(() => SearchRepository());
  sl.registerLazySingleton<PropertyRepository>(() => PropertyRepository());
  sl.registerLazySingleton<AppSettingsRepository>(() => AppSettingsRepository());
  sl.registerLazySingleton<BookingRepository>(() => BookingRepository());


  sl.registerFactory<PropertyBloc>(() => PropertyBloc(sl())); // ✅ FIX: register PropertyBloc

  // Register blocs
  sl.registerFactory(() => AuthBloc());
}
