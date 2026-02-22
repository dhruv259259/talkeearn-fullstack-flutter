import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class ListenToMessages {
  final ChatRepository _repository;

  ListenToMessages(this._repository);

  Stream<MessageEntity> call(String sessionId) {
    return _repository.listenToMessages(sessionId);
  }
}
