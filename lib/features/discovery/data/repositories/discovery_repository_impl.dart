import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/host_entity.dart';
import '../../domain/repositories/discovery_repository.dart';
import '../datasources/discovery_remote_data_source.dart';

class DiscoveryRepositoryImpl implements DiscoveryRepository {
  final DiscoveryRemoteDataSource _remote;
  final NetworkInfo _networkInfo;

  DiscoveryRepositoryImpl({
    required DiscoveryRemoteDataSource remote,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<HostEntity>>> getHosts({
    int page = 1,
    int pageSize = 20,
    String? query,
    List<String>? tags,
  }) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final hosts = await _remote.getHosts(
        page: page,
        pageSize: pageSize,
        query: query,
        tags: tags,
      );
      return Right(hosts);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, HostEntity>> getHostById(String hostId) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final host = await _remote.getHostById(hostId);
      return Right(host);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, HostEntity>> updateProfile({
    required String name,
    required String bio,
  }) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final host = await _remote.updateProfile(name: name, bio: bio);
      return Right(host);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, HostEntity>> updateRates({
    required double audioRate,
    required double videoRate,
    required double messageRate,
  }) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final host = await _remote.updateRates(
        audioRate: audioRate,
        videoRate: videoRate,
        messageRate: messageRate,
      );
      return Right(host);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, HostEntity>> updateAvailability({
    required HostAvailability availability,
  }) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final host = await _remote.updateAvailability(availability: availability);
      return Right(host);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}
