import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/host_entity.dart';
import '../repositories/discovery_repository.dart';

class UpdateHostProfile implements UseCase<HostEntity, UpdateProfileParams> {
  final DiscoveryRepository _repository;

  UpdateHostProfile(this._repository);

  @override
  Future<Either<Failure, HostEntity>> call(UpdateProfileParams params) {
    return _repository.updateProfile(
      name: params.name,
      bio: params.bio,
    );
  }
}

class UpdateProfileParams extends Equatable {
  final String name;
  final String bio;

  const UpdateProfileParams({required this.name, required this.bio});

  @override
  List<Object?> get props => [name, bio];
}
