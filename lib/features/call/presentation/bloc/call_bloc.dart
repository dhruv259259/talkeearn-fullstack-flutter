import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/agora_service.dart';
import '../../data/models/active_call_model.dart';
import '../../domain/entities/call_session_entity.dart';
import '../../domain/entities/active_call_entity.dart';
import '../../domain/usecases/accept_call.dart';
import '../../domain/usecases/cancel_call.dart';
import '../../domain/usecases/decline_call.dart';
import '../../domain/usecases/end_call.dart';
import '../../domain/usecases/initiate_call.dart';
import '../../domain/usecases/listen_to_billing_updates.dart';
import '../../domain/usecases/listen_to_call_status.dart';
import '../../domain/usecases/start_audio_media.dart';
import '../../domain/usecases/video_upgrade_usecases.dart';
import 'call_event.dart';
import 'call_state.dart';

class CallBloc extends Bloc<CallEvent, CallState> {
  final InitiateCall _initiateCall;
  final AcceptCall _acceptCall;
  final DeclineCall _declineCall;
  final CancelCall _cancelCall;
  final EndCall _endCall;
  final StartAudioMedia _startAudioMedia;
  final RequestVideoUpgrade _requestVideoUpgrade;
  final AcceptVideoUpgrade _acceptVideoUpgrade;
  final DeclineVideoUpgrade _declineVideoUpgrade;
  final ToggleVideo _toggleVideo;
  final ListenToCallStatus _listenToCallStatus;
  final ListenToBillingUpdates _listenToBillingUpdates;
  final AgoraService agoraService;
  
  StreamSubscription? _statusSubscription;
  StreamSubscription? _billingSubscription;

  CallBloc({
    required InitiateCall initiateCall,
    required AcceptCall acceptCall,
    required DeclineCall declineCall,
    required CancelCall cancelCall,
    required EndCall endCall,
    required StartAudioMedia startAudioMedia,
    required RequestVideoUpgrade requestVideoUpgrade,
    required AcceptVideoUpgrade acceptVideoUpgrade,
    required DeclineVideoUpgrade declineVideoUpgrade,
    required ToggleVideo toggleVideo,
    required ListenToCallStatus listenToCallStatus,
    required ListenToBillingUpdates listenToBillingUpdates,
    required AgoraService agoraService,
  })  : _initiateCall = initiateCall,
        _acceptCall = acceptCall,
        _declineCall = declineCall,
        _cancelCall = cancelCall,
        _endCall = endCall,
        _startAudioMedia = startAudioMedia,
        _requestVideoUpgrade = requestVideoUpgrade,
        _acceptVideoUpgrade = acceptVideoUpgrade,
        _declineVideoUpgrade = declineVideoUpgrade,
        _toggleVideo = toggleVideo,
        _listenToCallStatus = listenToCallStatus,
        _listenToBillingUpdates = listenToBillingUpdates,
        this.agoraService = agoraService,
        super(const CallInitial()) {
    on<InitiateCallRequested>(_onInitiateCall);
    on<AcceptCallRequested>(_onAcceptCall);
    on<DeclineCallRequested>(_onDeclineCall);
    on<CancelCallRequested>(_onCancelCall);
    on<EndCallRequested>(_onEndCall);
    on<CallStateUpdated>(_onCallStateUpdated);
    on<BillingTickReceived>(_onBillingTick);
    on<LowBalanceWarningReceived>(_onLowBalanceWarning);
    on<AutoEndReceived>(_onAutoEnd);
    on<ToggleMuteRequested>(_onToggleMute);
    on<ToggleSpeakerRequested>(_onToggleSpeaker);
    // Video Upgrade
    on<RequestVideoUpgradeRequested>(_onRequestVideoUpgrade);
    on<AcceptVideoUpgradeRequested>(_onAcceptVideoUpgrade);
    on<DeclineVideoUpgradeRequested>(_onDeclineVideoUpgrade);
    on<ToggleCameraRequested>(_onToggleCamera);
    on<SwitchCameraRequested>(_onSwitchCamera);
    on<VideoUpgradeRequestReceived>(_onVideoUpgradeRequestReceived);
    on<VideoUpgradeAcceptedReceived>(_onVideoUpgradeAcceptedReceived);
    on<RemoteVideoToggleReceived>(_onRemoteVideoToggleReceived);

    _statusSubscription = _listenToCallStatus().listen((session) {
      add(CallStateUpdated(session));
    });

    _billingSubscription = _listenToBillingUpdates().listen((activeCall) {
      add(BillingTickReceived(activeCall));
    });
  }

  Future<void> _onInitiateCall(InitiateCallRequested event, Emitter<CallState> emit) async {
    emit(Calling(hostName: event.hostName));
    final result = await _initiateCall(InitiateCallParams(
      hostId: event.hostId,
      type: event.type,
    ));
    result.fold(
      (failure) => emit(CallError(failure.message)),
      (_) => null,
    );
  }

  Future<void> _onAcceptCall(AcceptCallRequested event, Emitter<CallState> emit) async {
    final result = await _acceptCall(event.sessionId);
    result.fold(
      (failure) => emit(CallError(failure.message)),
      (_) => null,
    );
  }

  Future<void> _onDeclineCall(DeclineCallRequested event, Emitter<CallState> emit) async {
    final result = await _declineCall(event.sessionId);
    result.fold(
      (failure) => emit(CallError(failure.message)),
      (_) => emit(const CallInitial()),
    );
  }

  Future<void> _onCancelCall(CancelCallRequested event, Emitter<CallState> emit) async {
    final result = await _cancelCall(event.sessionId);
    result.fold(
      (failure) => emit(CallError(failure.message)),
      (_) => emit(const CallInitial()),
    );
  }

  Future<void> _onEndCall(EndCallRequested event, Emitter<CallState> emit) async {
    final currentState = state;
    ActiveCallEntity? lastData;
    if (currentState is CallActive) {
      lastData = currentState.activeData;
    }

    await agoraService.leaveChannel();
    final result = await _endCall(event.sessionId);
    
    if (lastData != null) {
      emit(CallSummary(
        sessionId: lastData.sessionId,
        totalDuration: lastData.currentDuration,
        totalCost: lastData.runningCost,
        hostEarnings: lastData.hostEarnings,
        participantName: currentState is CallActive ? (lastData.callerId == '' ? 'Host' : 'Participant') : 'Participant',
        type: currentState is CallActive ? currentState.session.callType : CallType.audio,
        isCaller: lastData.callerId != '',
      ));
    } else {
      result.fold(
        (failure) => emit(CallError(failure.message)),
        (_) => emit(const CallEnded('Call ended')),
      );
      _resetToInitial(emit);
    }
  }

  Future<void> _onCallStateUpdated(CallStateUpdated event, Emitter<CallState> emit) async {
    final session = event.session;
    final currentState = state;
    
    switch (session.status) {
      case CallStatus.initiated:
        break;
      case CallStatus.ringing:
        if (state is Calling) {
          emit(Calling(hostName: (state as Calling).hostName, sessionId: session.sessionId));
        } else {
          emit(IncomingCall(session: session, callerName: 'Caller')); 
        }
        break;
      case CallStatus.active:
        if (state is! CallActive) {
          emit(CallActive(session));
          await _startAudioMedia(session.sessionId);
        }
        break;
      case CallStatus.ended:
        ActiveCallEntity? lastData;
        if (currentState is CallActive) {
          lastData = currentState.activeData;
        }

        await agoraService.leaveChannel();
        
        if (lastData != null) {
          emit(CallSummary(
            sessionId: lastData.sessionId,
            totalDuration: lastData.currentDuration,
            totalCost: lastData.runningCost,
            hostEarnings: lastData.hostEarnings,
            participantName: 'Participant',
            type: currentState is CallActive ? currentState.session.callType : CallType.audio,
            isCaller: lastData.callerId != '',
          ));
        } else {
          emit(const CallEnded('Call completed'));
          _resetToInitial(emit);
        }
        break;
      case CallStatus.declined:
        emit(const CallEnded('Host declined the call'));
        _resetToInitial(emit);
        break;
      case CallStatus.expired:
        emit(const CallEnded('No answer'));
        _resetToInitial(emit);
        break;
      case CallStatus.cancelled:
        emit(const CallInitial());
        break;
    }
  }

  Future<void> _onBillingTick(BillingTickReceived event, Emitter<CallState> emit) async {
    if (state is CallActive) {
      final currentState = state as CallActive;
      final activeCall = event.activeCall;
      
      if (activeCall.agoraToken != null && currentState.activeData?.agoraToken == null) {
        if (activeCall.isVideoEnabled || currentState.session.callType == CallType.video) {
          await agoraService.joinVideoChannel(
            token: activeCall.agoraToken!,
            channelId: activeCall.sessionId,
            uid: 0,
          );
        } else {
          await agoraService.joinAudioChannel(
            token: activeCall.agoraToken!,
            channelId: activeCall.sessionId,
            uid: 0,
          );
        }
      }

      emit(currentState.copyWith(activeData: activeCall));
    }
  }

  void _onLowBalanceWarning(LowBalanceWarningReceived event, Emitter<CallState> emit) {
    if (state is CallActive) {
      emit((state as CallActive).copyWith(warningMessage: event.message));
    }
  }

  Future<void> _onAutoEnd(AutoEndReceived event, Emitter<CallState> emit) async {
    await agoraService.leaveChannel();
    emit(CallEnded(event.reason));
    _resetToInitial(emit);
  }

  Future<void> _onToggleMute(ToggleMuteRequested event, Emitter<CallState> emit) async {
    if (state is CallActive) {
      final currentState = state as CallActive;
      final newMuteStatus = !currentState.isMuted;
      await agoraService.muteLocalAudio(newMuteStatus);
      emit(currentState.copyWith(isMuted: newMuteStatus));
    }
  }

  Future<void> _onToggleSpeaker(ToggleSpeakerRequested event, Emitter<CallState> emit) async {
    if (state is CallActive) {
      final currentState = state as CallActive;
      final newSpeakerStatus = !currentState.isSpeakerOn;
      await agoraService.setSpeakerphoneOn(newSpeakerStatus);
      emit(currentState.copyWith(isSpeakerOn: newSpeakerStatus));
    }
  }

  Future<void> _onRequestVideoUpgrade(RequestVideoUpgradeRequested event, Emitter<CallState> emit) async {
    if (state is CallActive) {
      final currentState = state as CallActive;
      await _requestVideoUpgrade(currentState.session.sessionId);
    }
  }

  Future<void> _onAcceptVideoUpgrade(AcceptVideoUpgradeRequested event, Emitter<CallState> emit) async {
    if (state is CallActive) {
      final currentState = state as CallActive;
      await _acceptVideoUpgrade(currentState.session.sessionId);
      await agoraService.upgradeToVideo();
      emit(currentState.copyWith(isUpgradePending: false));
    }
  }

  Future<void> _onDeclineVideoUpgrade(DeclineVideoUpgradeRequested event, Emitter<CallState> emit) async {
    if (state is CallActive) {
      final currentState = state as CallActive;
      await _declineVideoUpgrade(currentState.session.sessionId);
      emit(currentState.copyWith(isUpgradePending: false));
    }
  }

  Future<void> _onToggleCamera(ToggleCameraRequested event, Emitter<CallState> emit) async {
    if (state is CallActive) {
      final currentState = state as CallActive;
      final newCameraStatus = !currentState.isCameraOn;
      await agoraService.muteLocalVideo(!newCameraStatus);
      await _toggleVideo(currentState.session.sessionId, newCameraStatus);
      emit(currentState.copyWith(isCameraOn: newCameraStatus));
    }
  }

  Future<void> _onSwitchCamera(SwitchCameraRequested event, Emitter<CallState> emit) async {
    await agoraService.switchCamera();
  }

  void _onVideoUpgradeRequestReceived(VideoUpgradeRequestReceived event, Emitter<CallState> emit) {
    if (state is CallActive) {
      emit((state as CallActive).copyWith(isUpgradePending: true));
    }
  }

  Future<void> _onVideoUpgradeAcceptedReceived(VideoUpgradeAcceptedReceived event, Emitter<CallState> emit) async {
    if (state is CallActive) {
      await agoraService.upgradeToVideo();
    }
  }

  void _onRemoteVideoToggleReceived(RemoteVideoToggleReceived event, Emitter<CallState> emit) {
    if (state is CallActive) {
      emit((state as CallActive).copyWith(isRemoteVideoEnabled: event.enabled));
    }
  }

  void _resetToInitial(Emitter<CallState> emit) {
    Future.delayed(const Duration(seconds: 2), () {
      if (!isClosed) {
        add(const CallStateUpdated(CallSessionEntity(
          sessionId: '',
          callerId: '',
          hostId: '',
          callType: CallType.audio,
          status: CallStatus.cancelled,
          rate: 0,
        )));
      }
    });
  }

  @override
  Future<void> close() {
    _statusSubscription?.cancel();
    _billingSubscription?.cancel();
    agoraService.dispose();
    return super.close();
  }
}

extension on ActiveCallEntity {
  Map<String, dynamic> toStatsMap() => {
    'session_id': sessionId,
    'caller_id': callerId,
    'host_id': hostId,
    'audio_rate': audioRate,
    'video_rate': videoRate,
    'is_video_enabled': isVideoEnabled,
    'current_duration': currentDuration,
    'running_cost': runningCost,
    'host_earnings': hostEarnings,
    'agora_token': agoraToken,
  };
}
