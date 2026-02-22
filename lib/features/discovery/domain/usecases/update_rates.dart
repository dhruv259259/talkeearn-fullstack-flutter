import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/host_entity.dart';
import '../repositories/discovery_repository.dart';

class UpdateRates implements UseCase<HostEntity, UpdateRatesParams> {
  final DiscoveryRepository _repository;

  UpdateRates(this._repository);

  @override
  Future<Either<Failure, HostEntity>> call(UpdateRatesParams params) {
    return _repository.updateRates(
      audioRate: params.audioRate,
      videoRate: params.videoRate,
      messageRate: params.messageRate,
    );
  }
}

class UpdateRatesParams extends Equatable {
  final double audioRate;
  final double videoRate;
  final double messageRate;

  const UpdateRatesParams({
    required this.audioRate,
    required this.videoRate,
    required this.messageRate,
  });

  @override
  List<Object?> get props => [audioRate, videoRate, messageRate];
}
