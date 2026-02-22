import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../../core/network/network_info.dart';
import '../../core/services/socket_service.dart';
import '../../core/services/agora_service.dart';
import 'data/datasources/call_remote_data_source.dart';
import 'data/repositories/call_repository_impl.dart';
import 'domain/repositories/call_repository.dart';
import 'domain/usecases/accept_call.dart';
import 'domain/usecases/cancel_call.dart';
import 'domain/usecases/decline_call.dart';
import 'domain/usecases/end_call.dart';
import 'domain/usecases/initiate_call.dart';
import 'domain/usecases/listen_to_billing_updates.dart';
import 'domain/usecases/listen_to_call_status.dart';
import 'domain/usecases/start_audio_media.dart';
import 'domain/usecases/video_upgrade_usecases.dart';
import 'presentation/bloc/call_bloc.dart';

void initCallDependencies(GetIt sl) {
  // ─── Services ──────────────────────────────────────────────────────────
  if (!sl.isRegistered<AgoraService>()) {
    sl.registerLazySingleton(() => AgoraService());
  }

  // ─── Data Sources ──────────────────────────────────────────────────────
  sl.registerLazySingleton<CallRemoteDataSource>(
    () => CallRemoteDataSourceImpl(sl<SocketService>(), sl<Dio>()),
  );

  // ─── Repository ────────────────────────────────────────────────────────
  sl.registerLazySingleton<CallRepository>(
    () => CallRepositoryImpl(
      remote: sl<CallRemoteDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  // ─── Use Cases ─────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => InitiateCall(sl<CallRepository>()));
  sl.registerLazySingleton(() => AcceptCall(sl<CallRepository>()));
  sl.registerLazySingleton(() => DeclineCall(sl<CallRepository>()));
  sl.registerLazySingleton(() => CancelCall(sl<CallRepository>()));
  sl.registerLazySingleton(() => EndCall(sl<CallRepository>()));
  sl.registerLazySingleton(() => StartAudioMedia(sl<CallRepository>()));
  sl.registerLazySingleton(() => RequestVideoUpgrade(sl<CallRepository>()));
  sl.registerLazySingleton(() => AcceptVideoUpgrade(sl<CallRepository>()));
  sl.registerLazySingleton(() => DeclineVideoUpgrade(sl<CallRepository>()));
  sl.registerLazySingleton(() => ToggleVideo(sl<CallRepository>()));
  sl.registerLazySingleton(() => ListenToCallStatus(sl<CallRepository>()));
  sl.registerLazySingleton(() => ListenToBillingUpdates(sl<CallRepository>()));

  // ─── Bloc ──────────────────────────────────────────────────────────────
  sl.registerFactory<CallBloc>(
    () => CallBloc(
      initiateCall: sl<InitiateCall>(),
      acceptCall: sl<AcceptCall>(),
      declineCall: sl<DeclineCall>(),
      cancelCall: sl<CancelCall>(),
      endCall: sl<EndCall>(),
      startAudioMedia: sl<StartAudioMedia>(),
      requestVideoUpgrade: sl<RequestVideoUpgrade>(),
      acceptVideoUpgrade: sl<AcceptVideoUpgrade>(),
      declineVideoUpgrade: sl<DeclineVideoUpgrade>(),
      toggleVideo: sl<ToggleVideo>(),
      listenToCallStatus: sl<ListenToCallStatus>(),
      listenToBillingUpdates: sl<ListenToBillingUpdates>(),
      agoraService: sl<AgoraService>(),
    ),
  );
}
