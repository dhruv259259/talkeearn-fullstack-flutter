import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/wallet_entity.dart';
import '../repositories/billing_repository.dart';

class GetTransactionHistory implements UseCase<List<TransactionEntity>, NoParams> {
  final BillingRepository _repository;

  GetTransactionHistory(this._repository);

  @override
  Future<Either<Failure, List<TransactionEntity>>> call(NoParams params) {
    return _repository.getTransactionHistory();
  }
}
