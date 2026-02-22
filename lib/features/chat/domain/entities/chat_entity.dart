import 'package:equatable/equatable.dart';

class MessageEntity extends Equatable {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final DateTime sentAt;
  final bool isRead;
  final double? creditCost;

  const MessageEntity({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.sentAt,
    required this.isRead,
    this.creditCost,
  });

  @override
  List<Object?> get props =>
      [id, chatId, senderId, content, sentAt, isRead, creditCost];
}

class ChatEntity extends Equatable {
  final String id;
  final String callerId;
  final String hostId;
  final MessageEntity? lastMessage;
  final int unreadCount;

  const ChatEntity({
    required this.id,
    required this.callerId,
    required this.hostId,
    this.lastMessage,
    required this.unreadCount,
  });

  @override
  List<Object?> get props =>
      [id, callerId, hostId, lastMessage, unreadCount];
}
