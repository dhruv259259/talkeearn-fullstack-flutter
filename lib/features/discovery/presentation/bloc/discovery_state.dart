part of 'discovery_bloc.dart';

abstract class DiscoveryState extends Equatable {
  const DiscoveryState();

  @override
  List<Object?> get props => [];
}

class DiscoveryInitial extends DiscoveryState {
  const DiscoveryInitial();
}

class DiscoveryLoading extends DiscoveryState {
  const DiscoveryLoading();
}

class HostsLoaded extends DiscoveryState {
  final List<HostEntity> hosts;

  const HostsLoaded({required this.hosts});

  @override
  List<Object?> get props => [hosts];
}

class HostProfileLoaded extends DiscoveryState {
  final HostEntity host;

  const HostProfileLoaded({required this.host});

  @override
  List<Object?> get props => [host];
}

class DiscoveryError extends DiscoveryState {
  final String message;

  const DiscoveryError({required this.message});

  @override
  List<Object?> get props => [message];
}
