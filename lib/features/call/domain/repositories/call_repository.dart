import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/active_call_entity.dart';
import '../entities/call_session_entity.dart';

abstract class CallRepository {
  Future<Either<Failure, void>> initiateCall({
    required String hostId,
    required CallType type,
  });

  Future<Either<Failure, void>> cancelCall(String sessionId);

  Future<Either<Failure, void>> acceptCall(String sessionId);

  Future<Either<Failure, void>> declineCall(String sessionId);

  Future<Either<Failure, void>> endCall(String sessionId);

  Future<Either<Failure, void>> joinMedia(String sessionId);

  Future<Either<Failure, void>> requestVideoUpgrade(String sessionId);

  Future<Either<Failure, void>> acceptVideoUpgrade(String sessionId);

  Future<Either<Failure, void>> declineVideoUpgrade(String sessionId);

  Future<Either<Failure, void>> toggleVideo(String sessionId, bool enabled);

  Stream<CallSessionEntity> listenToCallStatus();

  Stream<ActiveCallEntity> listenToBillingUpdates();
}
