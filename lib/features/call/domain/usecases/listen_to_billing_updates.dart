import '../entities/active_call_entity.dart';
import '../repositories/call_repository.dart';

class ListenToBillingUpdates {
  final CallRepository _repository;

  ListenToBillingUpdates(this._repository);

  Stream<ActiveCallEntity> call() {
    return _repository.listenToBillingUpdates();
  }
}
