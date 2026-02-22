import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/call_bloc.dart';
import '../bloc/call_event.dart';
import '../bloc/call_state.dart';
import '../../domain/entities/call_session_entity.dart';

class VideoCallScreen extends StatelessWidget {
  const VideoCallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CallBloc, CallState>(
      listener: (context, state) {
        if (state is CallEnded || state is CallInitial) {
          Navigator.of(context).pop();
        }
        if (state is CallActive && state.isUpgradePending) {
          _showUpgradeDialog(context);
        }
      },
      builder: (context, state) {
        if (state is! CallActive) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        final session = state.session;
        final activeData = state.activeData;
        final agoraService = context.read<CallBloc>().agoraService;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              // Remote Video
              Center(
                child: state.isRemoteVideoEnabled
                    ? AgoraVideoView(
                        controller: VideoViewController.remote(
                          rtcEngine: agoraService.engine!,
                          canvas: const VideoCanvas(uid: 0), // Use 0 for primary remote
                          connection: RtcConnection(channelId: session.sessionId),
                        ),
                      )
                    : _RemoteVideoDisabledPlaceholder(),
              ),

              // Local Video Preview
              Positioned(
                top: 50,
                right: 20,
                child: Container(
                  width: 120,
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24, width: 2),
                    color: AppColors.backgroundDark,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: state.isCameraOn
                        ? AgoraVideoView(
                            controller: VideoViewController(
                              rtcEngine: agoraService.engine!,
                              canvas: const VideoCanvas(uid: 0),
                            ),
                          )
                        : const Center(child: Icon(Icons.videocam_off, color: Colors.white)),
                  ),
                ),
              ),

              // UI Overlays
              SafeArea(
                child: Column(
                  children: [
                    _TopOverlay(
                      duration: activeData?.currentDuration ?? 0,
                      rate: session.callType == CallType.video ? activeData?.videoRate ?? 0 : activeData?.audioRate ?? 0,
                      isCaller: session.callerId != '', // Simplified
                    ),
                    const Spacer(),
                    _VideoControls(
                      isMuted: state.isMuted,
                      isCameraOn: state.isCameraOn,
                      onToggleMute: () => context.read<CallBloc>().add(const ToggleMuteRequested()),
                      onToggleCamera: () => context.read<CallBloc>().add(const ToggleCameraRequested()),
                      onSwitchCamera: () => context.read<CallBloc>().add(const SwitchCameraRequested()),
                      onEndCall: () => context.read<CallBloc>().add(EndCallRequested(session.sessionId)),
                    ),
                  ],
                ),
              ),
              
              if (state.warningMessage != null)
                Positioned(
                  top: 120,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                    child: Text(state.warningMessage!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.error), textAlign: TextAlign.center),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showUpgradeDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Upgrade to Video?'),
        content: const Text('The other user wants to upgrade this call to video.'),
        actions: [
          TextButton(
            onPressed: () {
              context.read<CallBloc>().add(const DeclineVideoUpgradeRequested());
              Navigator.pop(context);
            },
            child: const Text('Decline'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<CallBloc>().add(const AcceptVideoUpgradeRequested());
              Navigator.pop(context);
            },
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }
}

class _TopOverlay extends StatelessWidget {
  final int duration;
  final double rate;
  final bool isCaller;

  const _TopOverlay({required this.duration, required this.rate, required this.isCaller});

  @override
  Widget build(BuildContext context) {
    final min = (duration / 60).floor();
    final sec = duration % 60;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black54, Colors.transparent],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}',
                style: AppTextStyles.headlineSmall.copyWith(color: Colors.white, fontFamily: 'monospace'),
              ),
              if (isCaller)
                Text('${rate.toStringAsFixed(1)} ¢/min', style: AppTextStyles.labelSmall.copyWith(color: Colors.white70)),
            ],
          ),
          const Icon(Icons.security, color: Colors.green, size: 20),
        ],
      ),
    );
  }
}

class _VideoControls extends StatelessWidget {
  final bool isMuted;
  final bool isCameraOn;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleCamera;
  final VoidCallback onSwitchCamera;
  final VoidCallback onEndCall;

  const _VideoControls({
    required this.isMuted,
    required this.isCameraOn,
    required this.onToggleMute,
    required this.onToggleCamera,
    required this.onSwitchCamera,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _CircleButton(
            icon: isMuted ? Icons.mic_off : Icons.mic,
            color: isMuted ? AppColors.error : Colors.white24,
            onTap: onToggleMute,
          ),
          _CircleButton(
            icon: isCameraOn ? Icons.videocam : Icons.videocam_off,
            color: isCameraOn ? Colors.white24 : AppColors.error,
            onTap: onToggleCamera,
          ),
          _CircleButton(
            icon: Icons.switch_camera,
            color: Colors.white24,
            onTap: onSwitchCamera,
          ),
          _CircleButton(
            icon: Icons.call_end,
            color: AppColors.error,
            onTap: onEndCall,
            size: 64,
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double size;

  const _CircleButton({required this.icon, required this.color, required this.onTap, this.size = 50});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        child: Icon(icon, color: Colors.white, size: size * 0.5),
      ),
    );
  }
}

class _RemoteVideoDisabledPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircleAvatar(radius: 50, backgroundColor: Colors.white10, child: Icon(Icons.person, size: 50, color: Colors.white24)),
        const SizedBox(height: 16),
        Text('Participant disabled video', style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70)),
      ],
    );
  }
}
