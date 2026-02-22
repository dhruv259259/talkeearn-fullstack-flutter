import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/call_session_entity.dart';

class CallStatusOverlay extends StatelessWidget {
  final CallSessionEntity session;

  const CallStatusOverlay({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStatusDot(),
          const SizedBox(width: 8),
          Text(
            _getStatusText(),
            style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDot() {
    Color color;
    switch (session.status) {
      case CallStatus.ringing:
        color = AppColors.warning;
        break;
      case CallStatus.active:
        color = AppColors.success;
        break;
      default:
        color = AppColors.textDisabled;
    }

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  String _getStatusText() {
    switch (session.status) {
      case CallStatus.ringing:
        return 'Ringing';
      case CallStatus.active:
        return 'In Call';
      case CallStatus.ended:
        return 'Call Ended';
      default:
        return 'Connecting...';
    }
  }
}
