import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../datasources/call_remote_data_source.dart';
import '../models/active_call_model.dart';
import '../../domain/entities/active_call_entity.dart';
import '../../domain/entities/call_session_entity.dart';
import '../../domain/repositories/call_repository.dart';

class CallRepositoryImpl implements CallRepository {
  final CallRemoteDataSource _remote;
  final NetworkInfo _networkInfo;

  CallRepositoryImpl({
    required CallRemoteDataSource remote,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, void>> initiateCall({
    required String hostId,
    required CallType type,
  }) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      _remote.initiateCall(hostId: hostId, type: type);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> cancelCall(String sessionId) async {
    try {
      _remote.cancelCall(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> acceptCall(String sessionId) async {
    try {
      _remote.acceptCall(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> declineCall(String sessionId) async {
    try {
      _remote.declineCall(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> endCall(String sessionId) async {
    try {
      await _remote.endCall(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> joinMedia(String sessionId) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      await _remote.preauthorize(sessionId);
      await _remote.joinMedia(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> requestVideoUpgrade(String sessionId) async {
    try {
      _remote.requestVideoUpgrade(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> acceptVideoUpgrade(String sessionId) async {
    try {
      _remote.acceptVideoUpgrade(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> declineVideoUpgrade(String sessionId) async {
    try {
      _remote.declineVideoUpgrade(sessionId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleVideo(String sessionId, bool enabled) async {
    try {
      _remote.toggleVideo(sessionId, enabled);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Stream<CallSessionEntity> listenToCallStatus() {
    return _remote.listenToCallStatus();
  }

  @override
  Stream<ActiveCallEntity> listenToBillingUpdates() {
    return _remote.listenToBillingUpdates().map((json) => ActiveCallModel.fromJson(json));
  }
}
