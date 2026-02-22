import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/host_entity.dart';
import '../repositories/discovery_repository.dart';

class GetHostProfile implements UseCase<HostEntity, String> {
  final DiscoveryRepository _repository;

  GetHostProfile(this._repository);

  @override
  Future<Either<Failure, HostEntity>> call(String hostId) {
    return _repository.getHostById(hostId);
  }
}
