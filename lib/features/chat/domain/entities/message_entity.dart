import 'package:equatable/equatable.dart';

enum MessageStatus { sent, delivered, read, failed }

class MessageEntity extends Equatable {
  final String id;
  final String sessionId;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final MessageStatus status;
  final String? idempotencyKey;

  const MessageEntity({
    required this.id,
    required this.sessionId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    required this.status,
    this.idempotencyKey,
  });

  @override
  List<Object?> get props => [
        id,
        sessionId,
        senderId,
        receiverId,
        content,
        timestamp,
        status,
        idempotencyKey,
      ];
}
