import '../../../core/errors/failure.dart';
import '../datasources/data_exception.dart';

Failure mapFailure(Object e) => switch (e) {
  Failure f => f,
  NetworkException() => const NetworkFailure(),
  ServerException() => const ServerFailure(),
  UnauthorizedException() => const UnauthorizedFailure(),
  InvalidRequestException() => const ValidationFailure(),
  LocalStorageException() => const StorageFailure(),
  _ => const UnknownFailure(),
};
