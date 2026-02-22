import '../entities/call_session_entity.dart';
import '../repositories/call_repository.dart';

class ListenToCallStatus {
  final CallRepository _repository;

  ListenToCallStatus(this._repository);

  Stream<CallSessionEntity> call() {
    return _repository.listenToCallStatus();
  }
}
