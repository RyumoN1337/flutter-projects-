import 'failure.dart';

sealed class Result<T> {
  const Result();
  T getOrThrow() => switch (this) {
    Success<T>(:final value) => value,
    Failed<T>(:final failure) => throw failure,
  };
}

final class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);
}

final class Failed<T> extends Result<T> {
  final Failure failure;
  const Failed(this.failure);
}

Future<Result<T>> attempt<T>(Future<T> Function() operation) async {
  try {
    return Success(await operation());
  } on Failure catch (f) {
    return Failed(f);
  } catch (_) {
    return const Failed(UnknownFailure());
  }
}
