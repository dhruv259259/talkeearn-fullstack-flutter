import 'package:equatable/equatable.dart';
import '../../domain/entities/call_session_entity.dart';
import '../../domain/entities/active_call_entity.dart';

abstract class CallEvent extends Equatable {
  const CallEvent();

  @override
  List<Object?> get props => [];
}

class InitiateCallRequested extends CallEvent {
  final String hostId;
  final String hostName;
  final CallType type;

  const InitiateCallRequested({
    required this.hostId,
    required this.hostName,
    required this.type,
  });

  @override
  List<Object?> get props => [hostId, hostName, type];
}

class IncomingCallReceived extends CallEvent {
  final CallSessionEntity session;
  const IncomingCallReceived(this.session);

  @override
  List<Object?> get props => [session];
}

class AcceptCallRequested extends CallEvent {
  final String sessionId;
  const AcceptCallRequested(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class DeclineCallRequested extends CallEvent {
  final String sessionId;
  const DeclineCallRequested(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class CancelCallRequested extends CallEvent {
  final String sessionId;
  const CancelCallRequested(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class CallStateUpdated extends CallEvent {
  final CallSessionEntity session;
  const CallStateUpdated(this.session);

  @override
  List<Object?> get props => [session];
}

class MediaReadyReceived extends CallEvent {
  final String sessionId;
  const MediaReadyReceived(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class BillingTickReceived extends CallEvent {
  final ActiveCallEntity activeCall;
  const BillingTickReceived(this.activeCall);

  @override
  List<Object?> get props => [activeCall];
}

class LowBalanceWarningReceived extends CallEvent {
  final String message;
  const LowBalanceWarningReceived(this.message);

  @override
  List<Object?> get props => [message];
}

class AutoEndReceived extends CallEvent {
  final String reason;
  const AutoEndReceived(this.reason);

  @override
  List<Object?> get props => [reason];
}

class EndCallRequested extends CallEvent {
  final String sessionId;
  const EndCallRequested(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class ToggleMuteRequested extends CallEvent {
  const ToggleMuteRequested();
}

class ToggleSpeakerRequested extends CallEvent {
  const ToggleSpeakerRequested();
}

class RequestVideoUpgradeRequested extends CallEvent {
  const RequestVideoUpgradeRequested();
}

class AcceptVideoUpgradeRequested extends CallEvent {
  const AcceptVideoUpgradeRequested();
}

class DeclineVideoUpgradeRequested extends CallEvent {
  const DeclineVideoUpgradeRequested();
}

class SwitchCameraRequested extends CallEvent {
  const SwitchCameraRequested();
}

class ToggleCameraRequested extends CallEvent {
  const ToggleCameraRequested();
}

class VideoUpgradeRequestReceived extends CallEvent {
  const VideoUpgradeRequestReceived();
}

class VideoUpgradeAcceptedReceived extends CallEvent {
  const VideoUpgradeAcceptedReceived();
}

class RemoteVideoToggleReceived extends CallEvent {
  final bool enabled;
  const RemoteVideoToggleReceived(this.enabled);

  @override
  List<Object?> get props => [enabled];
}
