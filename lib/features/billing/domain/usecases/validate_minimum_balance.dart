import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/wallet_entity.dart';
import '../repositories/billing_repository.dart';

class ValidateMinimumBalance implements UseCase<ValidationResult, String> {
  final BillingRepository _repository;

  ValidateMinimumBalance(this._repository);

  @override
  Future<Either<Failure, ValidationResult>> call(String hostId) {
    return _repository.validateMinimumBalance(hostId);
  }
}
