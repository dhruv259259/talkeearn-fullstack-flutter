import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/call_repository.dart';

class StartAudioMedia {
  final CallRepository _repository;

  StartAudioMedia(this._repository);

  Future<Either<Failure, void>> call(String sessionId) {
    return _repository.joinMedia(sessionId);
  }
}
