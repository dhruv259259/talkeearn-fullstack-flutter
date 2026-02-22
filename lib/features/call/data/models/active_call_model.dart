import '../../domain/entities/active_call_entity.dart';

class ActiveCallModel extends ActiveCallEntity {
  const ActiveCallModel({
    required super.sessionId,
    required super.callerId,
    required super.hostId,
    required super.audioRate,
    required super.videoRate,
    super.isVideoEnabled = false,
    super.startTime,
    super.currentDuration,
    super.runningCost,
    super.hostEarnings,
    super.agoraToken,
  });

  factory ActiveCallModel.fromJson(Map<String, dynamic> json) {
    return ActiveCallModel(
      sessionId: json['session_id']?.toString() ?? '',
      callerId: json['caller_id']?.toString() ?? '',
      hostId: json['host_id']?.toString() ?? '',
      audioRate: (json['audio_rate'] as num?)?.toDouble() ?? 0.0,
      videoRate: (json['video_rate'] as num?)?.toDouble() ?? 0.0,
      isVideoEnabled: json['is_video_enabled'] ?? false,
      startTime: json['start_time'] != null ? DateTime.parse(json['start_time'].toString()) : null,
      currentDuration: (json['current_duration'] as num?)?.toInt() ?? 0,
      runningCost: (json['running_cost'] as num?)?.toDouble() ?? 0.0,
      hostEarnings: (json['host_earnings'] as num?)?.toDouble() ?? 0.0,
      agoraToken: json['agora_token']?.toString(),
    );
  }
}
