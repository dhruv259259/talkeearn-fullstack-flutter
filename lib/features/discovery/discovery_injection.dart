import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/network/network_info.dart';
import 'data/datasources/discovery_remote_data_source.dart';
import 'data/repositories/discovery_repository_impl.dart';
import 'domain/repositories/discovery_repository.dart';
import 'domain/usecases/get_host_profile.dart';
import 'domain/usecases/get_hosts_list.dart';
import 'domain/usecases/update_availability.dart';
import 'domain/usecases/update_host_profile.dart';
import 'domain/usecases/update_rates.dart';
import 'presentation/bloc/discovery_bloc.dart';

void initDiscoveryDependencies(GetIt sl) {
  // ─── Data Sources ──────────────────────────────────────────────────────
  sl.registerLazySingleton<DiscoveryRemoteDataSource>(
    () => DiscoveryRemoteDataSourceImpl(sl<Dio>()),
  );

  // ─── Repository ────────────────────────────────────────────────────────
  sl.registerLazySingleton<DiscoveryRepository>(
    () => DiscoveryRepositoryImpl(
      remote: sl<DiscoveryRemoteDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  // ─── Use Cases ─────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetHostsList(sl<DiscoveryRepository>()));
  sl.registerLazySingleton(() => GetHostProfile(sl<DiscoveryRepository>()));
  sl.registerLazySingleton(() => UpdateHostProfile(sl<DiscoveryRepository>()));
  sl.registerLazySingleton(() => UpdateRates(sl<DiscoveryRepository>()));
  sl.registerLazySingleton(() => UpdateAvailability(sl<DiscoveryRepository>()));

  // ─── Bloc ──────────────────────────────────────────────────────────────
  sl.registerFactory<DiscoveryBloc>(
    () => DiscoveryBloc(
      getHostsList: sl<GetHostsList>(),
      getHostProfile: sl<GetHostProfile>(),
      updateHostProfile: sl<UpdateHostProfile>(),
      updateRates: sl<UpdateRates>(),
      updateAvailability: sl<UpdateAvailability>(),
    ),
  );
}
