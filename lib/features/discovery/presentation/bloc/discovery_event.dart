part of 'discovery_bloc.dart';

abstract class DiscoveryEvent extends Equatable {
  const DiscoveryEvent();

  @override
  List<Object?> get props => [];
}

class LoadHosts extends DiscoveryEvent {
  const LoadHosts();
}

class RefreshHosts extends DiscoveryEvent {
  const RefreshHosts();
}

class SelectHost extends DiscoveryEvent {
  final String hostId;

  const SelectHost({required this.hostId});

  @override
  List<Object?> get props => [hostId];
}

class UpdateHostProfileEvent extends DiscoveryEvent {
  final String name;
  final String bio;

  const UpdateHostProfileEvent({required this.name, required this.bio});

  @override
  List<Object?> get props => [name, bio];
}

class UpdateRatesEvent extends DiscoveryEvent {
  final double audioRate;
  final double videoRate;
  final double messageRate;

  const UpdateRatesEvent({
    required this.audioRate,
    required this.videoRate,
    required this.messageRate,
  });

  @override
  List<Object?> get props => [audioRate, videoRate, messageRate];
}

class UpdateAvailabilityEvent extends DiscoveryEvent {
  final HostAvailability availability;

  const UpdateAvailabilityEvent({required this.availability});

  @override
  List<Object?> get props => [availability];
}
