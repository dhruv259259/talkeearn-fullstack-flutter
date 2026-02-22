import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/wallet_entity.dart';
import '../repositories/billing_repository.dart';

class GetWalletBalance implements UseCase<WalletEntity, NoParams> {
  final BillingRepository _repository;

  GetWalletBalance(this._repository);

  @override
  Future<Either<Failure, WalletEntity>> call(NoParams params) {
    return _repository.getWallet();
  }
}
