import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/call_repository.dart';

class EndCall {
  final CallRepository _repository;

  EndCall(this._repository);

  Future<Either<Failure, void>> call(String sessionId) {
    return _repository.endCall(sessionId);
  }
}
