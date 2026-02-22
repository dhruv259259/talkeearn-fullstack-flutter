import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/call_repository.dart';

class CancelCall {
  final CallRepository _repository;

  CancelCall(this._repository);

  Future<Either<Failure, void>> call(String sessionId) {
    return _repository.cancelCall(sessionId);
  }
}
