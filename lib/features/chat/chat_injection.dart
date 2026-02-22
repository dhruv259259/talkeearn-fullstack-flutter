import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/network/network_info.dart';
import '../../core/services/socket_service.dart';
import 'data/datasources/chat_remote_data_source.dart';
import 'data/repositories/chat_repository_impl.dart';
import 'domain/repositories/chat_repository.dart';
import 'domain/usecases/get_chat_history.dart';
import 'domain/usecases/listen_to_messages.dart';
import 'domain/usecases/send_message.dart';
import 'presentation/bloc/chat_bloc.dart';

void initChatDependencies(GetIt sl) {
  // ─── Data Sources ──────────────────────────────────────────────────────
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(
      dio: sl<Dio>(),
      socket: sl<SocketService>(),
    ),
  );

  // ─── Repository ────────────────────────────────────────────────────────
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      remote: sl<ChatRemoteDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  // ─── Use Cases ─────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetChatHistory(sl<ChatRepository>()));
  sl.registerLazySingleton(() => SendMessage(sl<ChatRepository>()));
  sl.registerLazySingleton(() => ListenToMessages(sl<ChatRepository>()));

  // ─── Bloc ──────────────────────────────────────────────────────────────
  sl.registerFactory<ChatBloc>(
    () => ChatBloc(
      getChatHistory: sl<GetChatHistory>(),
      sendMessage: sl<SendMessage>(),
      listenToMessages: sl<ListenToMessages>(),
    ),
  );
}
