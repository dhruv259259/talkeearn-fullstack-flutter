import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/socket_service.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<MessageModel>> getChatHistory(String sessionId);
  void sendMessage(MessageModel message);
  Stream<MessageModel> listenToMessages(String sessionId);
  void joinChat(String sessionId);
  void leaveChat(String sessionId);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final Dio _dio;
  final SocketService _socket;

  ChatRemoteDataSourceImpl({
    required Dio dio,
    required SocketService socket,
  })  : _dio = dio,
        _socket = socket;

  @override
  Future<List<MessageModel>> getChatHistory(String sessionId) async {
    try {
      final response = await _dio.get('/chat/$sessionId/history');
      return (response.data as List)
          .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message']?.toString() ?? e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  void sendMessage(MessageModel message) {
    _socket.emit('send_message', message.toJson());
  }

  @override
  Stream<MessageModel> listenToMessages(String sessionId) {
    return _socket.messageStream
        .where((data) => data['session_id'] == sessionId)
        .map((data) => MessageModel.fromJson(data));
  }

  @override
  void joinChat(String sessionId) {
    _socket.emit('join_chat', {'session_id': sessionId});
  }

  @override
  void leaveChat(String sessionId) {
    _socket.emit('leave_chat', {'session_id': sessionId});
  }
}
