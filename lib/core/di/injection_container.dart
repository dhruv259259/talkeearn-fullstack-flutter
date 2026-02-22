import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../services/socket_service.dart';
import '../storage/secure_storage_service.dart';

// Features
import '../../features/auth/auth_injection.dart';
import '../../features/discovery/discovery_injection.dart';
import '../../features/chat/chat_injection.dart';
import '../../features/call/call_injection.dart';
import '../../features/billing/billing_injection.dart';
import '../../features/notifications/notifications_injection.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // ─── CORE ────────────────────────────────────────────────────────────────

  // Connectivity
  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  // Network Info
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<Connectivity>()),
  );

  // Secure Storage
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
  );

  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageServiceImpl(sl<FlutterSecureStorage>()),
  );

  // HTTP Client
  sl.registerLazySingleton<DioClient>(() => DioClient());
  sl.registerLazySingleton<Dio>(() => sl<DioClient>().dio);
  
  // Real-time Service
  sl.registerLazySingleton<SocketService>(() => SocketService(sl<SecureStorageService>()));

  // ─── FEATURES ────────────────────────────────────────────────────────────
  initAuthDependencies(sl);
  initDiscoveryDependencies(sl);
  initChatDependencies(sl);
  initCallDependencies(sl);
  initBillingDependencies(sl);
  initNotificationsDependencies(sl);
}
