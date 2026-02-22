import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/host_entity.dart';

abstract class DiscoveryRepository {
  // Caller side
  Future<Either<Failure, List<HostEntity>>> getHosts({
    int page = 1,
    int pageSize = 20,
    String? query,
    List<String>? tags,
  });

  Future<Either<Failure, HostEntity>> getHostById(String hostId);

  // Host side
  Future<Either<Failure, HostEntity>> updateProfile({
    required String name,
    required String bio,
  });

  Future<Either<Failure, HostEntity>> updateRates({
    required double audioRate,
    required double videoRate,
    required double messageRate,
  });

  Future<Either<Failure, HostEntity>> updateAvailability({
    required HostAvailability availability,
  });
}
