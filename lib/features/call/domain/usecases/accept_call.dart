import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/call_repository.dart';

class AcceptCall {
  final CallRepository _repository;

  AcceptCall(this._repository);

  Future<Either<Failure, void>> call(String sessionId) {
    return _repository.acceptCall(sessionId);
  }
}
