import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/call_bloc.dart';
import '../bloc/call_event.dart';
import '../bloc/call_state.dart';
import '../../domain/entities/call_session_entity.dart';

class CallSummaryScreen extends StatelessWidget {
  final CallSummary summary;

  const CallSummaryScreen({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  summary.type == CallType.video ? Icons.videocam : Icons.call,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Call Finished',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Session Summary',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 48),
              _SummaryRow(
                label: 'Duration',
                value: _formatDuration(summary.totalDuration),
              ),
              const Divider(color: AppColors.border, height: 32),
              if (summary.isCaller) ...[
                _SummaryRow(
                  label: 'Total Spent',
                  value: '${summary.totalCost.toStringAsFixed(1)} ¢',
                  valueColor: AppColors.error,
                ),
              ] else ...[
                _SummaryRow(
                  label: 'Earnings',
                  value: '${summary.hostEarnings.toStringAsFixed(1)} ¢',
                  valueColor: AppColors.success,
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Set status to cancelled/initial to clear the bloc state
                    context.read<CallBloc>().add(const CallStateUpdated(CallSessionEntity(
                      sessionId: '',
                      callerId: '',
                      hostId: '',
                      callType: CallType.audio,
                      status: CallStatus.cancelled,
                      rate: 0,
                    )));
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Back to Home', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.titleMedium.copyWith(color: AppColors.textSecondary)),
        Text(
          value,
          style: AppTextStyles.headlineSmall.copyWith(
            color: valueColor ?? AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
