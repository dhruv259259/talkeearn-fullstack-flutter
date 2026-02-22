import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/call_bloc.dart';
import '../bloc/call_event.dart';
import '../bloc/call_state.dart';
import '../../domain/entities/call_session_entity.dart';
import 'video_call_screen.dart';

class AudioCallScreen extends StatelessWidget {
  const AudioCallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: BlocConsumer<CallBloc, CallState>(
        listener: (context, state) {
          if (state is CallEnded || state is CallInitial) {
            Navigator.of(context).pop();
          }
          if (state is CallActive) {
             if (state.session.callType == CallType.video) {
                // Upgraded to video!
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const VideoCallScreen()),
                );
             } else if (state.isUpgradePending) {
                _showUpgradeDialog(context);
             }
          }
        },
        builder: (context, state) {
          if (state is! CallActive) return const SizedBox.shrink();

          final session = state.session;
          final activeData = state.activeData;
          final isCaller = session.callerId != ''; // Simplified logic for mock

          return SafeArea(
            child: Column(
              children: [
                const Spacer(),
                const CircleAvatar(
                  radius: 60,
                  backgroundColor: AppColors.backgroundCard,
                  child: Icon(Icons.person, size: 60, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                Text(
                  isCaller ? 'Talking to Host' : 'Talking to Caller',
                  style: AppTextStyles.headlineMedium,
                ),
                const SizedBox(height: 12),
                _TimerWidget(duration: activeData?.currentDuration ?? 0),
                const SizedBox(height: 24),
                if (isCaller) ...[
                  _BillingSummaryRow(
                    label: 'Rate',
                    value: '${activeData?.audioRate.toStringAsFixed(1)} ¢/min',
                  ),
                  _BillingSummaryRow(
                    label: 'Cost',
                    value: '${activeData?.runningCost.toStringAsFixed(1)} ¢',
                  ),
                ] else ...[
                  _BillingSummaryRow(
                    label: 'Earnings',
                    value: '${activeData?.hostEarnings.toStringAsFixed(1)} ¢',
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<CallBloc>().add(const RequestVideoUpgradeRequested());
                  },
                  icon: const Icon(Icons.videocam),
                  label: const Text('Request Video'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
                if (state.warningMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                    child: Text(
                      state.warningMessage!,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
                    ),
                  ),
                const Spacer(),
                _CallControls(
                  isMuted: state.isMuted,
                  isSpeakerOn: state.isSpeakerOn,
                  onEndCall: () {
                    context.read<CallBloc>().add(EndCallRequested(session.sessionId));
                  },
                  onToggleMute: () {
                    context.read<CallBloc>().add(const ToggleMuteRequested());
                  },
                  onToggleSpeaker: () {
                    context.read<CallBloc>().add(const ToggleSpeakerRequested());
                  },
                ),
                const SizedBox(height: 60),
              ],
            ),
          );
        },
      ),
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

class _TimerWidget extends StatelessWidget {
  final int duration;
  const _TimerWidget({required this.duration});

  @override
  Widget build(BuildContext context) {
    final minutes = (duration / 60).floor();
    final seconds = duration % 60;
    return Text(
      '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
      style: AppTextStyles.headlineLarge.copyWith(
        fontFamily: 'monospace',
        color: AppColors.success,
      ),
    );
  }
}

class _BillingSummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _BillingSummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary)),
          Text(value, style: AppTextStyles.titleMedium),
        ],
      ),
    );
  }
}

class _CallControls extends StatelessWidget {
  final bool isMuted;
  final bool isSpeakerOn;
  final VoidCallback onEndCall;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleSpeaker;

  const _CallControls({
    required this.isMuted,
    required this.isSpeakerOn,
    required this.onEndCall,
    required this.onToggleMute,
    required this.onToggleSpeaker,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ControlButton(
          icon: isMuted ? Icons.mic_off : Icons.mic,
          label: 'Mute',
          isActive: isMuted,
          onPressed: onToggleMute,
        ),
        _ControlButton(
          icon: Icons.call_end,
          label: 'End',
          color: AppColors.error,
          onPressed: onEndCall,
        ),
        _ControlButton(
          icon: isSpeakerOn ? Icons.volume_up : Icons.volume_down,
          label: 'Speaker',
          isActive: isSpeakerOn,
          onPressed: onToggleSpeaker,
        ),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final bool isActive;
  final VoidCallback onPressed;

  const _ControlButton({
    required this.icon,
    required this.label,
    this.color,
    this.isActive = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = color ?? (isActive ? AppColors.primary : AppColors.backgroundCard);
    return Column(
      children: [
        GestureDetector(
          onTap: onPressed,
          child: Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: themeColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}
