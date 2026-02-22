import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/call_repository.dart';

class DeclineCall {
  final CallRepository _repository;

  DeclineCall(this._repository);

  Future<Either<Failure, void>> call(String sessionId) {
    return _repository.declineCall(sessionId);
  }
}
