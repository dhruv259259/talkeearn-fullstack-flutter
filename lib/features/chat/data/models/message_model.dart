import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.sessionId,
    required super.senderId,
    required super.receiverId,
    required super.content,
    required super.timestamp,
    required super.status,
    super.idempotencyKey,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id']?.toString() ?? '',
      sessionId: json['session_id']?.toString() ?? '',
      senderId: json['sender_id']?.toString() ?? '',
      receiverId: json['receiver_id']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'].toString())
          : DateTime.now(),
      status: _parseStatus(json['status']?.toString()),
      idempotencyKey: json['idempotency_key']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_id': sessionId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
      'idempotency_key': idempotencyKey,
    };
  }

  static MessageStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'sent':
        return MessageStatus.sent;
      case 'delivered':
        return MessageStatus.delivered;
      case 'read':
        return MessageStatus.read;
      case 'failed':
        return MessageStatus.failed;
      default:
        return MessageStatus.sent;
    }
  }

  MessageModel copyWith({
    String? id,
    MessageStatus? status,
  }) {
    return MessageModel(
      id: id ?? this.id,
      sessionId: sessionId,
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      timestamp: timestamp,
      status: status ?? this.status,
      idempotencyKey: idempotencyKey,
    );
  }
}
