import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class GetChatHistory implements UseCase<List<MessageEntity>, String> {
  final ChatRepository _repository;

  GetChatHistory(this._repository);

  @override
  Future<Either<Failure, List<MessageEntity>>> call(String sessionId) {
    return _repository.getChatHistory(sessionId);
  }
}
