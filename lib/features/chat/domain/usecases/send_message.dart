import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class SendMessage implements UseCase<void, MessageEntity> {
  final ChatRepository _repository;

  SendMessage(this._repository);

  @override
  Future<Either<Failure, void>> call(MessageEntity message) {
    return _repository.sendMessage(message);
  }
}
