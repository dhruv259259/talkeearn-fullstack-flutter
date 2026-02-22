import 'package:equatable/equatable.dart';
import '../../domain/entities/call_session_entity.dart';
import '../../domain/entities/active_call_entity.dart';

abstract class CallState extends Equatable {
  const CallState();

  @override
  List<Object?> get props => [];
}

class CallInitial extends CallState {
  const CallInitial();
}

class Calling extends CallState {
  final String hostName;
  final String? sessionId;

  const Calling({required this.hostName, this.sessionId});

  @override
  List<Object?> get props => [hostName, sessionId];
}

class IncomingCall extends CallState {
  final CallSessionEntity session;
  final String callerName;

  const IncomingCall({required this.session, required this.callerName});

  @override
  List<Object?> get props => [session, callerName];
}

class CallActive extends CallState {
  final CallSessionEntity session;
  final ActiveCallEntity? activeData;
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isCameraOn;
  final bool isRemoteVideoEnabled;
  final bool isUpgradePending;
  final String? warningMessage;

  const CallActive(
    this.session, {
    this.activeData,
    this.isMuted = false,
    this.isSpeakerOn = false,
    this.isCameraOn = true,
    this.isRemoteVideoEnabled = true,
    this.isUpgradePending = false,
    this.warningMessage,
  });

  @override
  List<Object?> get props => [
        session,
        activeData,
        isMuted,
        isSpeakerOn,
        isCameraOn,
        isRemoteVideoEnabled,
        isUpgradePending,
        warningMessage
      ];

  CallActive copyWith({
    ActiveCallEntity? activeData,
    bool? isMuted,
    bool? isSpeakerOn,
    bool? isCameraOn,
    bool? isRemoteVideoEnabled,
    bool? isUpgradePending,
    String? warningMessage,
  }) {
    return CallActive(
      session,
      activeData: activeData ?? this.activeData,
      isMuted: isMuted ?? this.isMuted,
      isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      isRemoteVideoEnabled: isRemoteVideoEnabled ?? this.isRemoteVideoEnabled,
      isUpgradePending: isUpgradePending ?? this.isUpgradePending,
      warningMessage: warningMessage ?? this.warningMessage,
    );
  }
}

class CallEnded extends CallState {
  final String reason;
  const CallEnded(this.reason);

  @override
  List<Object?> get props => [reason];
}

class CallSummary extends CallState {
  final String sessionId;
  final int totalDuration;
  final double totalCost;
  final double hostEarnings;
  final String participantName;
  final CallType type;
  final bool isCaller;

  const CallSummary({
    required this.sessionId,
    required this.totalDuration,
    required this.totalCost,
    required this.hostEarnings,
    required this.participantName,
    required this.type,
    required this.isCaller,
  });

  @override
  List<Object?> get props => [
        sessionId,
        totalDuration,
        totalCost,
        hostEarnings,
        participantName,
        type,
        isCaller,
      ];
}

class CallError extends CallState {
  final String message;
  const CallError(this.message);

  @override
  List<Object?> get props => [message];
}
