import 'package:equatable/equatable.dart';

class ActiveCallEntity extends Equatable {
  final String sessionId;
  final String callerId;
  final String hostId;
  final double audioRate;
  final double videoRate;
  final bool isVideoEnabled;
  final DateTime? startTime;
  final int currentDuration; // in seconds
  final double runningCost;
  final double hostEarnings;
  final String? agoraToken;

  const ActiveCallEntity({
    required this.sessionId,
    required this.callerId,
    required this.hostId,
    required this.audioRate,
    required this.videoRate,
    this.isVideoEnabled = false,
    this.startTime,
    this.currentDuration = 0,
    this.runningCost = 0.0,
    this.hostEarnings = 0.0,
    this.agoraToken,
  });

  @override
  List<Object?> get props => [
        sessionId,
        callerId,
        hostId,
        audioRate,
        videoRate,
        isVideoEnabled,
        startTime,
        currentDuration,
        runningCost,
        hostEarnings,
        agoraToken,
      ];

  ActiveCallEntity copyWith({
    int? currentDuration,
    double? runningCost,
    double? hostEarnings,
    String? agoraToken,
    DateTime? startTime,
    bool? isVideoEnabled,
  }) {
    return ActiveCallEntity(
      sessionId: sessionId,
      callerId: callerId,
      hostId: hostId,
      audioRate: audioRate,
      videoRate: videoRate,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      startTime: startTime ?? this.startTime,
      currentDuration: currentDuration ?? this.currentDuration,
      runningCost: runningCost ?? this.runningCost,
      hostEarnings: hostEarnings ?? this.hostEarnings,
      agoraToken: agoraToken ?? this.agoraToken,
    );
  }
}
