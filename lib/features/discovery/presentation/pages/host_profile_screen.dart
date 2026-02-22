import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../billing/presentation/bloc/wallet_bloc.dart';
import '../../domain/entities/host_entity.dart';
import '../bloc/discovery_bloc.dart';
import '../../../call/domain/entities/call_session_entity.dart';
import '../../../call/presentation/bloc/call_bloc.dart';
import '../../../call/presentation/bloc/call_event.dart';

class HostProfileScreen extends StatefulWidget {
  final String hostId;
  final HostEntity? initialHost;

  const HostProfileScreen({super.key, required this.hostId, this.initialHost});

  @override
  State<HostProfileScreen> createState() => _HostProfileScreenState();
}

class _HostProfileScreenState extends State<HostProfileScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialHost == null) {
      context.read<DiscoveryBloc>().add(SelectHost(hostId: widget.hostId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoveryBloc, DiscoveryState>(
      builder: (context, state) {
        final HostEntity? host = widget.initialHost ??
            (state is HostProfileLoaded ? state.host : null);

        if (host == null && state is DiscoveryLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (host == null && state is DiscoveryError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(state.message)),
          );
        }

        if (host == null) {
          return const Scaffold(body: Center(child: Text('Host not found.')));
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildAppBar(host),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                host.name,
                                style: AppTextStyles.headlineMedium.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.amber, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${host.rating} (${host.totalReviews} reviews)',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          _AvailabilityIndicator(availability: host.availability, isInCall: host.isInCall),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'About',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        host.bio,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Services',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _ServiceTile(
                        icon: Icons.mic_none,
                        title: 'Audio Call',
                        rate: host.audioRate,
                        onTap: () {
                          context.read<CallBloc>().add(InitiateCallRequested(
                            hostId: host.id,
                            hostName: host.name,
                            type: CallType.audio,
                          ));
                        },
                      ),
                      const SizedBox(height: 12),
                      _ServiceTile(
                        icon: Icons.videocam_outlined,
                        title: 'Video Call',
                        rate: host.videoRate,
                        onTap: () {
                          context.read<CallBloc>().add(InitiateCallRequested(
                            hostId: host.id,
                            hostName: host.name,
                            type: CallType.video,
                          ));
                        },
                      ),
                      const SizedBox(height: 12),
                      _ServiceTile(
                        icon: Icons.chat_bubble_outline,
                        title: 'Message',
                        rate: host.messageRate,
                        onTap: () {
                          // Using host.id as sessionId for mock purposes
                          final path = '${RouteNames.callerShell}/${RouteNames.callerChat}/chat/${host.id}';
                          context.push('$path?hostName=${Uri.encodeComponent(host.name)}');
                        },
                      ),
                      const SizedBox(height: 100), // Space for FAB/Bottom buttons
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar(HostEntity host) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      actions: [
        BlocBuilder<WalletBloc, WalletState>(
          builder: (context, state) {
            final balance = state is WalletLoaded ? state.wallet.balance : 0;
            return Container(
              margin: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('${balance.toStringAsFixed(0)} ¢'),
                selected: false,
                onSelected: (_) {},
                avatar: const Icon(Icons.account_balance_wallet_outlined, size: 16),
              ),
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: host.avatarUrl != null
            ? Image.network(host.avatarUrl!, fit: BoxFit.cover)
            : Container(
                color: AppColors.backgroundElevated,
                child: const Icon(Icons.person, size: 100, color: AppColors.textDisabled),
              ),
      ),
    );
  }
}

class _AvailabilityIndicator extends StatelessWidget {
  final HostAvailability availability;
  final bool isInCall;

  const _AvailabilityIndicator({required this.availability, required this.isInCall});

  @override
  Widget build(BuildContext context) {
    Color color = AppColors.success;
    String text = 'Online';

    if (isInCall) {
      color = AppColors.warning;
      text = 'In Call';
    } else {
      switch (availability) {
        case HostAvailability.online:
          color = AppColors.success;
          text = 'Online';
          break;
        case HostAvailability.busy:
          color = AppColors.warning;
          text = 'Busy';
          break;
        case HostAvailability.offline:
          color = AppColors.textDisabled;
          text = 'Offline';
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppTextStyles.labelSmall.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final double rate;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.rate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${rate.toStringAsFixed(0)}¢',
                  style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary),
                ),
                Text(
                  title == 'Message' ? 'per message' : 'per minute',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
