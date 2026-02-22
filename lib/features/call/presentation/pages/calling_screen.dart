import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/call_bloc.dart';
import '../bloc/call_event.dart';
import '../bloc/call_state.dart';

class CallingScreen extends StatelessWidget {
  const CallingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: BlocConsumer<CallBloc, CallState>(
        listener: (context, state) {
          if (state is CallEnded || state is CallInitial) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          String hostName = 'Host';
          String status = 'Calling...';
          String? sessionId;

          if (state is Calling) {
            hostName = state.hostName;
            sessionId = state.sessionId;
            status = sessionId != null ? 'Ringing...' : 'Initiating...';
          }

          return SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                const CircleAvatar(
                  radius: 60,
                  backgroundColor: AppColors.backgroundCard,
                  child: Icon(Icons.person, size: 60, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                Text(hostName, style: AppTextStyles.headlineMedium),
                const SizedBox(height: 8),
                Text(status, style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary)),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 60),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _CallActionButton(
                        icon: Icons.call_end,
                        color: AppColors.error,
                        onPressed: () {
                          if (sessionId != null) {
                            context.read<CallBloc>().add(CancelCallRequested(sessionId));
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CallActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _CallActionButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 72,
        width: 72,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    );
  }
}
