import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/call_bloc.dart';
import '../bloc/call_event.dart';
import '../bloc/call_state.dart';

class IncomingCallScreen extends StatelessWidget {
  const IncomingCallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: BlocConsumer<CallBloc, CallState>(
        listener: (context, state) {
          if (state is CallActive || state is CallEnded || state is CallInitial) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          if (state is! IncomingCall) return const SizedBox.shrink();

          final session = state.session;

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
                Text(state.callerName, style: AppTextStyles.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  'Incoming ${session.callType.name} Call...',
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 60),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _CallActionButton(
                        icon: Icons.close,
                        color: AppColors.error,
                        onPressed: () {
                          context.read<CallBloc>().add(DeclineCallRequested(session.sessionId));
                        },
                      ),
                      _CallActionButton(
                        icon: Icons.check,
                        color: AppColors.success,
                        onPressed: () {
                          context.read<CallBloc>().add(AcceptCallRequested(session.sessionId));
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
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    );
  }
}
