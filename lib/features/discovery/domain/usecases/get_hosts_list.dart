import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/host_entity.dart';
import '../repositories/discovery_repository.dart';

class GetHostsList implements UseCase<List<HostEntity>, GetHostsParams> {
  final DiscoveryRepository _repository;

  GetHostsList(this._repository);

  @override
  Future<Either<Failure, List<HostEntity>>> call(GetHostsParams params) {
    return _repository.getHosts(
      page: params.page,
      pageSize: params.pageSize,
      query: params.query,
      tags: params.tags,
    );
  }
}

class GetHostsParams extends Equatable {
  final int page;
  final int pageSize;
  final String? query;
  final List<String>? tags;

  const GetHostsParams({
    this.page = 1,
    this.pageSize = 20,
    this.query,
    this.tags,
  });

  @override
  List<Object?> get props => [page, pageSize, query, tags];
}
