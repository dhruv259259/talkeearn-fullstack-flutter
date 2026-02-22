import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/wallet_entity.dart';

abstract class BillingRepository {
  Future<Either<Failure, WalletEntity>> getWallet();
  Future<Either<Failure, List<TransactionEntity>>> getTransactionHistory();
  Future<Either<Failure, WalletEntity>> purchaseCredits(double amount);
  Future<Either<Failure, ValidationResult>> validateMinimumBalance(String hostId);
}
