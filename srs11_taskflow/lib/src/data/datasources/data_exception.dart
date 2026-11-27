sealed class DataException implements Exception {
  const DataException();
}

final class NetworkException extends DataException {
  const NetworkException();
}

final class ServerException extends DataException {
  const ServerException();
}

final class UnauthorizedException extends DataException {
  const UnauthorizedException();
}

final class InvalidRequestException extends DataException {
  const InvalidRequestException();
}

final class LocalStorageException extends DataException {
  const LocalStorageException();
}

final class UnexpectedDataException extends DataException {
  const UnexpectedDataException();
}
