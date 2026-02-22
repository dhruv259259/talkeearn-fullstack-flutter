import '../../domain/entities/call_session_entity.dart';

class CallModel extends CallSessionEntity {
  const CallModel({
    required super.sessionId,
    required super.callerId,
    required super.hostId,
    required super.callType,
    required super.status,
    super.startTime,
    super.endTime,
    required super.rate,
  });

  factory CallModel.fromJson(Map<String, dynamic> json) {
    return CallModel(
      sessionId: json['session_id']?.toString() ?? '',
      callerId: json['caller_id']?.toString() ?? '',
      hostId: json['host_id']?.toString() ?? '',
      callType: _parseCallType(json['call_type']?.toString()),
      status: _parseStatus(json['status']?.toString()),
      startTime: json['start_time'] != null ? DateTime.parse(json['start_time'].toString()) : null,
      endTime: json['end_time'] != null ? DateTime.parse(json['end_time'].toString()) : null,
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'caller_id': callerId,
      'host_id': hostId,
      'call_type': callType.name,
      'status': status.name,
      'start_time': startTime?.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'rate': rate,
    };
  }

  static CallType _parseCallType(String? type) {
    return type?.toLowerCase() == 'video' ? CallType.video : CallType.audio;
  }

  static CallStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'initiated':
        return CallStatus.initiated;
      case 'ringing':
        return CallStatus.ringing;
      case 'active':
        return CallStatus.active;
      case 'ended':
        return CallStatus.ended;
      case 'declined':
        return CallStatus.declined;
      case 'expired':
        return CallStatus.expired;
      case 'cancelled':
        return CallStatus.cancelled;
      default:
        return CallStatus.initiated;
    }
  }
}
