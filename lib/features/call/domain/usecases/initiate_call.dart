import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/call_session_entity.dart';
import '../repositories/call_repository.dart';

class InitiateCallParams {
  final String hostId;
  final CallType type;

  InitiateCallParams({required this.hostId, required this.type});
}

class InitiateCall {
  final CallRepository _repository;

  InitiateCall(this._repository);

  Future<Either<Failure, void>> call(InitiateCallParams params) {
    return _repository.initiateCall(hostId: params.hostId, type: params.type);
  }
}
