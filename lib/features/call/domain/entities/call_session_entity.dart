import 'package:equatable/equatable.dart';

enum CallType { audio, video }

enum CallStatus { initiated, ringing, active, ended, declined, expired, cancelled }

class CallSessionEntity extends Equatable {
  final String sessionId;
  final String callerId;
  final String hostId;
  final CallType callType;
  final CallStatus status;
  final DateTime? startTime;
  final DateTime? endTime;
  final double rate;

  const CallSessionEntity({
    required this.sessionId,
    required this.callerId,
    required this.hostId,
    required this.callType,
    required this.status,
    this.startTime,
    this.endTime,
    required this.rate,
  });

  @override
  List<Object?> get props => [
        sessionId,
        callerId,
        hostId,
        callType,
        status,
        startTime,
        endTime,
        rate,
      ];

  CallSessionEntity copyWith({
    CallStatus? status,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return CallSessionEntity(
      sessionId: sessionId,
      callerId: callerId,
      hostId: hostId,
      callType: callType,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      rate: rate,
    );
  }
}
