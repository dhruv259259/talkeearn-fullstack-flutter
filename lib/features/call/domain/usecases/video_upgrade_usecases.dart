import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/call_repository.dart';

class RequestVideoUpgrade {
  final CallRepository _repository;
  RequestVideoUpgrade(this._repository);

  Future<Either<Failure, void>> call(String sessionId) {
    return _repository.requestVideoUpgrade(sessionId);
  }
}

class AcceptVideoUpgrade {
  final CallRepository _repository;
  AcceptVideoUpgrade(this._repository);

  Future<Either<Failure, void>> call(String sessionId) {
    return _repository.acceptVideoUpgrade(sessionId);
  }
}

class DeclineVideoUpgrade {
  final CallRepository _repository;
  DeclineVideoUpgrade(this._repository);

  Future<Either<Failure, void>> call(String sessionId) {
    return _repository.declineVideoUpgrade(sessionId);
  }
}

class ToggleVideo {
  final CallRepository _repository;
  ToggleVideo(this._repository);

  Future<Either<Failure, void>> call(String sessionId, bool enabled) {
    return _repository.toggleVideo(sessionId, enabled);
  }
}
