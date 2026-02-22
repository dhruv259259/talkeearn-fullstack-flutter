import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _remote;
  final NetworkInfo _networkInfo;

  ChatRepositoryImpl({
    required ChatRemoteDataSource remote,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<MessageEntity>>> getChatHistory(String sessionId) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final messages = await _remote.getChatHistory(sessionId);
      return Right(messages);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendMessage(MessageEntity message) async {
    // Socket emit is fire-and-forget, but we handle errors via socket status events
    try {
      final model = message is MessageModel 
        ? message 
        : MessageModel(
            id: message.id,
            sessionId: message.sessionId,
            senderId: message.senderId,
            receiverId: message.receiverId,
            content: message.content,
            timestamp: message.timestamp,
            status: message.status,
            idempotencyKey: message.idempotencyKey,
          );
      _remote.sendMessage(model);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Stream<MessageEntity> listenToMessages(String sessionId) {
    return _remote.listenToMessages(sessionId);
  }

  @override
  Future<Either<Failure, void>> joinChat(String sessionId) async {
    try {
      _remote.joinChat(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> leaveChat(String sessionId) async {
    try {
      _remote.leaveChat(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}
