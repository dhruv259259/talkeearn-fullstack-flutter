import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/repositories/billing_repository.dart';
import '../datasources/wallet_remote_data_source.dart';

class BillingRepositoryImpl implements BillingRepository {
  final WalletRemoteDataSource _remote;
  final NetworkInfo _networkInfo;

  BillingRepositoryImpl({
    required WalletRemoteDataSource remote,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, WalletEntity>> getWallet() async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final wallet = await _remote.getWallet();
      return Right(wallet);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactionHistory() async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final transactions = await _remote.getTransactionHistory();
      return Right(transactions);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, WalletEntity>> purchaseCredits(double amount) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final wallet = await _remote.purchaseCredits(amount);
      return Right(wallet);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ValidationResult>> validateMinimumBalance(String hostId) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final result = await _remote.validateBalance(hostId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}
