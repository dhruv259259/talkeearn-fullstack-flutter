import 'package:equatable/equatable.dart';

class NotificationEntity extends Equatable {
  final String id;
  final String title;
  final String body;
  final String type; // 'call_incoming' | 'message' | 'credit' | 'system'
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final bool isRead;

  const NotificationEntity({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.payload,
    required this.createdAt,
    required this.isRead,
  });

  @override
  List<Object?> get props =>
      [id, title, body, type, payload, createdAt, isRead];
}
