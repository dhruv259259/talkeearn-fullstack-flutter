import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/wallet_entity.dart';
import '../repositories/billing_repository.dart';

class PurchaseCredits implements UseCase<WalletEntity, double> {
  final BillingRepository _repository;

  PurchaseCredits(this._repository);

  @override
  Future<Either<Failure, WalletEntity>> call(double amount) {
    return _repository.purchaseCredits(amount);
  }
}
