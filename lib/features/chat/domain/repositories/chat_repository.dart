import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  Future<Either<Failure, List<MessageEntity>>> getChatHistory(String sessionId);
  Future<Either<Failure, void>> sendMessage(MessageEntity message);
  Stream<MessageEntity> listenToMessages(String sessionId);
  Future<Either<Failure, void>> joinChat(String sessionId);
  Future<Either<Failure, void>> leaveChat(String sessionId);
}
