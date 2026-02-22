import 'package:equatable/equatable.dart';

class ChatSessionEntity extends Equatable {
  final String id;
  final String callerId;
  final String hostId;
  final double hostMessageRate;

  const ChatSessionEntity({
    required this.id,
    required this.callerId,
    required this.hostId,
    required this.hostMessageRate,
  });

  @override
  List<Object?> get props => [id, callerId, hostId, hostMessageRate];
}
