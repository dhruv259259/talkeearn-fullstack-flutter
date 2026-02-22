import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_names.dart';
import '../../../billing/presentation/bloc/wallet_bloc.dart';
import '../../domain/entities/host_entity.dart';
import '../bloc/discovery_bloc.dart';
import '../widgets/host_card.dart';

class HostsListScreen extends StatefulWidget {
  const HostsListScreen({super.key});

  @override
  State<HostsListScreen> createState() => _HostsListScreenState();
}

class _HostsListScreenState extends State<HostsListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DiscoveryBloc>().add(const LoadHosts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Hosts'),
        actions: [
          BlocBuilder<WalletBloc, WalletState>(
            builder: (context, state) {
              final balance = state is WalletLoaded ? state.wallet.balance : 0;
              return Container(
                margin: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('${balance.toStringAsFixed(0)} ¢'),
                  selected: false,
                  onSelected: (_) => context.push('${RouteNames.callerShell}/${RouteNames.callerWallet}'),
                  avatar: const Icon(Icons.account_balance_wallet_outlined, size: 16),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: implement filtering
            },
          ),
        ],
      ),
      body: BlocBuilder<DiscoveryBloc, DiscoveryState>(
        builder: (context, state) {
          if (state is DiscoveryLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DiscoveryError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  ElevatedButton(
                    onPressed: () => context.read<DiscoveryBloc>().add(const LoadHosts()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is HostsLoaded) {
            final filteredHosts = state.hosts;
            if (filteredHosts.isEmpty) {
              return const Center(child: Text('No hosts found.'));
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<DiscoveryBloc>().add(const RefreshHosts());
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredHosts.length,
                itemBuilder: (context, index) {
                  final host = filteredHosts[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: HostCard(
                      host: host,
                      onTap: host.availability == HostAvailability.offline || host.isInCall
                          ? null
                          : () {
                              context.push(
                                RouteNames.hostDetail.replaceAll(':hostId', host.id),
                                extra: host,
                              );
                            },
                    ),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
