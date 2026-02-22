import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/host_entity.dart';
import '../../domain/usecases/get_host_profile.dart';
import '../../domain/usecases/get_hosts_list.dart';
import '../../domain/usecases/update_availability.dart';
import '../../domain/usecases/update_host_profile.dart';
import '../../domain/usecases/update_rates.dart';

part 'discovery_event.dart';
part 'discovery_state.dart';

class DiscoveryBloc extends Bloc<DiscoveryEvent, DiscoveryState> {
  final GetHostsList _getHostsList;
  final GetHostProfile _getHostProfile;
  final UpdateHostProfile _updateHostProfile;
  final UpdateRates _updateRates;
  final UpdateAvailability _updateAvailability;

  DiscoveryBloc({
    required GetHostsList getHostsList,
    required GetHostProfile getHostProfile,
    required UpdateHostProfile updateHostProfile,
    required UpdateRates updateRates,
    required UpdateAvailability updateAvailability,
  })  : _getHostsList = getHostsList,
        _getHostProfile = getHostProfile,
        _updateHostProfile = updateHostProfile,
        _updateRates = updateRates,
        _updateAvailability = updateAvailability,
        super(const DiscoveryInitial()) {
    on<LoadHosts>(_onLoadHosts);
    on<RefreshHosts>(_onRefreshHosts);
    on<SelectHost>(_onSelectHost);
    on<UpdateHostProfileEvent>(_onUpdateHostProfile);
    on<UpdateRatesEvent>(_onUpdateRates);
    on<UpdateAvailabilityEvent>(_onUpdateAvailability);
  }

  Future<void> _onLoadHosts(LoadHosts event, Emitter<DiscoveryState> emit) async {
    emit(const DiscoveryLoading());
    final result = await _getHostsList(const GetHostsParams());
    result.fold(
      (failure) => emit(DiscoveryError(message: failure.message)),
      (hosts) => emit(HostsLoaded(hosts: hosts)),
    );
  }

  Future<void> _onRefreshHosts(RefreshHosts event, Emitter<DiscoveryState> emit) async {
    final result = await _getHostsList(const GetHostsParams());
    result.fold(
      (failure) => emit(DiscoveryError(message: failure.message)),
      (hosts) => emit(HostsLoaded(hosts: hosts)),
    );
  }

  Future<void> _onSelectHost(SelectHost event, Emitter<DiscoveryState> emit) async {
    emit(const DiscoveryLoading());
    final result = await _getHostProfile(event.hostId);
    result.fold(
      (failure) => emit(DiscoveryError(message: failure.message)),
      (host) => emit(HostProfileLoaded(host: host)),
    );
  }

  Future<void> _onUpdateHostProfile(
    UpdateHostProfileEvent event,
    Emitter<DiscoveryState> emit,
  ) async {
    emit(const DiscoveryLoading());
    final result = await _updateHostProfile(
      UpdateProfileParams(name: event.name, bio: event.bio),
    );
    result.fold(
      (failure) => emit(DiscoveryError(message: failure.message)),
      (host) => emit(HostProfileLoaded(host: host)),
    );
  }

  Future<void> _onUpdateRates(
    UpdateRatesEvent event,
    Emitter<DiscoveryState> emit,
  ) async {
    emit(const DiscoveryLoading());
    final result = await _updateRates(
      UpdateRatesParams(
        audioRate: event.audioRate,
        videoRate: event.videoRate,
        messageRate: event.messageRate,
      ),
    );
    result.fold(
      (failure) => emit(DiscoveryError(message: failure.message)),
      (host) => emit(HostProfileLoaded(host: host)),
    );
  }

  Future<void> _onUpdateAvailability(
    UpdateAvailabilityEvent event,
    Emitter<DiscoveryState> emit,
  ) async {
    emit(const DiscoveryLoading());
    final result = await _updateAvailability(event.availability);
    result.fold(
      (failure) => emit(DiscoveryError(message: failure.message)),
      (host) => emit(HostProfileLoaded(host: host)),
    );
  }
}
