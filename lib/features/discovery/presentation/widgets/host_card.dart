import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/host_entity.dart';

class HostCard extends StatelessWidget {
  final HostEntity host;
  final VoidCallback? onTap;

  const HostCard({super.key, required this.host, this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = host.availability == HostAvailability.offline || host.isInCall;
    final Color availabilityColor = _getAvailabilityColor();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Opacity(
          opacity: isDisabled ? 0.6 : 1.0,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar with availability indicator
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: host.avatarUrl != null ? NetworkImage(host.avatarUrl!) : null,
                      backgroundColor: AppColors.backgroundElevated,
                      child: host.avatarUrl == null ? const Icon(Icons.person, size: 40) : null,
                    ),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: availabilityColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.backgroundCard, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              host.name,
                              style: AppTextStyles.titleLarge.copyWith(
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _buildStatusBadge(),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        host.bio,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _RateIndicator(
                            icon: Icons.mic_none,
                            rate: host.audioRate,
                          ),
                          const SizedBox(width: 12),
                          _RateIndicator(
                            icon: Icons.videocam_outlined,
                            rate: host.videoRate,
                          ),
                          const SizedBox(width: 12),
                          _RateIndicator(
                            icon: Icons.chat_bubble_outline,
                            rate: host.messageRate,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    if (host.isInCall) {
      return _Badge(text: 'In Call', color: AppColors.warning);
    }
    switch (host.availability) {
      case HostAvailability.online:
        return _Badge(text: 'Online', color: AppColors.success);
      case HostAvailability.busy:
        return _Badge(text: 'Busy', color: AppColors.warning);
      case HostAvailability.offline:
        return _Badge(text: 'Offline', color: AppColors.textDisabled);
    }
  }

  Color _getAvailabilityColor() {
    if (host.isInCall) return AppColors.warning;
    switch (host.availability) {
      case HostAvailability.online:
        return AppColors.success;
      case HostAvailability.busy:
        return AppColors.warning;
      case HostAvailability.offline:
        return AppColors.textDisabled;
    }
  }
}

class _RateIndicator extends StatelessWidget {
  final IconData icon;
  final double rate;

  const _RateIndicator({required this.icon, required this.rate});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          '${rate.toStringAsFixed(0)}¢',
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 0.5),
      ),
      child: Text(
        text,
        style: AppTextStyles.labelSmall.copyWith(color: color, fontSize: 10),
      ),
    );
  }
}
