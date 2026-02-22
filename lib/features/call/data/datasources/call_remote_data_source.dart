import 'package:dio/dio.dart';
import '../../../../core/services/socket_service.dart';
import '../models/call_model.dart';
import '../../domain/entities/call_session_entity.dart';

abstract class CallRemoteDataSource {
  void initiateCall({required String hostId, required CallType type});
  void cancelCall(String sessionId);
  void acceptCall(String sessionId);
  void declineCall(String sessionId);
  Future<void> endCall(String sessionId);
  Future<void> joinMedia(String sessionId);
  Future<void> preauthorize(String sessionId);
  void requestVideoUpgrade(String sessionId);
  void acceptVideoUpgrade(String sessionId);
  void declineVideoUpgrade(String sessionId);
  void toggleVideo(String sessionId, bool enabled);
  Stream<CallModel> listenToCallStatus();
  Stream<Map<String, dynamic>> listenToBillingUpdates();
}

class CallRemoteDataSourceImpl implements CallRemoteDataSource {
  final SocketService _socket;
  final Dio _dio;

  CallRemoteDataSourceImpl(this._socket, this._dio);

  @override
  void initiateCall({required String hostId, required CallType type}) {
    _socket.emit('initiate_call', {
      'host_id': hostId,
      'call_type': type.name,
    });
  }

  @override
  void cancelCall(String sessionId) {
    _socket.emit('cancel_call', {'session_id': sessionId});
  }

  @override
  void acceptCall(String sessionId) {
    _socket.emit('accept_call', {'session_id': sessionId});
  }

  @override
  void declineCall(String sessionId) {
    _socket.emit('decline_call', {'session_id': sessionId});
  }

  @override
  Future<void> endCall(String sessionId) async {
    await _dio.post('/billing/end-session', data: {'session_id': sessionId});
    _socket.emit('end_call', {'session_id': sessionId});
  }

  @override
  Future<void> joinMedia(String sessionId) async {
    _socket.emit('join_media', {'session_id': sessionId});
  }

  @override
  Future<void> preauthorize(String sessionId) async {
    await _dio.post('/billing/preauthorize', data: {'session_id': sessionId});
  }

  @override
  void requestVideoUpgrade(String sessionId) {
    _socket.emit('upgrade_request', {'session_id': sessionId});
  }

  @override
  void acceptVideoUpgrade(String sessionId) {
    _socket.emit('upgrade_accepted', {'session_id': sessionId});
  }

  @override
  void declineVideoUpgrade(String sessionId) {
    _socket.emit('upgrade_declined', {'session_id': sessionId});
  }

  @override
  void toggleVideo(String sessionId, bool enabled) {
    _socket.emit('video_toggle', {
      'session_id': sessionId,
      'enabled': enabled,
    });
  }

  @override
  Stream<CallModel> listenToCallStatus() {
    return _socket.callStream.map((data) => CallModel.fromJson(data));
  }

  @override
  Stream<Map<String, dynamic>> listenToBillingUpdates() {
    return _socket.billingStream;
  }
}
