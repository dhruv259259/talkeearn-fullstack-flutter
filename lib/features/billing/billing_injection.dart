import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/network/network_info.dart';
import '../../core/services/socket_service.dart';
import 'data/datasources/wallet_remote_data_source.dart';
import 'data/repositories/billing_repository_impl.dart';
import 'domain/repositories/billing_repository.dart';
import 'domain/usecases/get_transaction_history.dart';
import 'domain/usecases/get_wallet_balance.dart';
import 'domain/usecases/purchase_credits.dart';
import 'domain/usecases/validate_minimum_balance.dart';
import 'presentation/bloc/wallet_bloc.dart';

void initBillingDependencies(GetIt sl) {
  // ─── Data Sources ──────────────────────────────────────────────────────
  sl.registerLazySingleton<WalletRemoteDataSource>(
    () => WalletRemoteDataSourceImpl(sl<Dio>()),
  );

  // ─── Repository ────────────────────────────────────────────────────────
  sl.registerLazySingleton<BillingRepository>(
    () => BillingRepositoryImpl(
      remote: sl<WalletRemoteDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  // ─── Use Cases ─────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetWalletBalance(sl<BillingRepository>()));
  sl.registerLazySingleton(() => GetTransactionHistory(sl<BillingRepository>()));
  sl.registerLazySingleton(() => PurchaseCredits(sl<BillingRepository>()));
  sl.registerLazySingleton(() => ValidateMinimumBalance(sl<BillingRepository>()));

  // ─── Bloc ──────────────────────────────────────────────────────────────
  sl.registerFactory<WalletBloc>(
    () => WalletBloc(
      getWalletBalance: sl<GetWalletBalance>(),
      getTransactionHistory: sl<GetTransactionHistory>(),
      purchaseCredits: sl<PurchaseCredits>(),
      validateMinimumBalance: sl<ValidateMinimumBalance>(),
      socketService: sl<SocketService>(),
    ),
  );
}
