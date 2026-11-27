sealed class Failure implements Exception {
  final String message;
  const Failure(this.message);
  @override
  String toString() => message;
}

final class NetworkFailure extends Failure {
  const NetworkFailure()
    : super(
        'Нет соединения с сервером. Проверьте интернет и повторите попытку.',
      );
}

final class ServerFailure extends Failure {
  const ServerFailure()
    : super('Сервис временно недоступен. Попробуйте позже.');
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure()
    : super('Сервис отклонил авторизацию. Проверьте настройки доступа.');
}

final class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Проверьте введённые данные.']);
}

final class StorageFailure extends Failure {
  const StorageFailure()
    : super(
        'Не удалось прочитать или сохранить локальные данные. Повторите попытку.',
      );
}

final class UnknownFailure extends Failure {
  const UnknownFailure()
    : super('Не удалось выполнить действие. Повторите попытку.');
}
