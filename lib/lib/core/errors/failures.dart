// lib/core/errors/failures.dart

import 'package:equatable/equatable.dart';

/// Base failure type for domain-level error representation.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Failure originating from a remote server error.
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server failure']);
}

/// Failure originating from a local cache operation.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache failure']);
}

/// Failure originating from network unavailability.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network failure']);
}
