import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure({required this.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

// Network
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection.'});
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

class TimeoutFailure extends Failure {
  const TimeoutFailure({super.message = 'Request timed out. Try again.'});
}

// Auth
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message = 'Session expired. Please login again.'});
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure({super.message = 'You do not have permission to perform this action.'});
}

// Cache / Storage
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Local storage error.'});
}

// Validation
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}

// Unknown
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.message = 'An unexpected error occurred.'});
}
