import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/host_entity.dart';
import '../repositories/discovery_repository.dart';

class UpdateAvailability implements UseCase<HostEntity, HostAvailability> {
  final DiscoveryRepository _repository;

  UpdateAvailability(this._repository);

  @override
  Future<Either<Failure, HostEntity>> call(HostAvailability params) {
    return _repository.updateAvailability(availability: params);
  }
}
