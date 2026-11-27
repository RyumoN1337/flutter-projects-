import 'dart:async';

import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';

Stream<Result<T>> observe<T>(Stream<T> Function() source) {
  try {
    return source()
        .map<Result<T>>((value) => Success(value))
        .transform(
          StreamTransformer<Result<T>, Result<T>>.fromHandlers(
            handleError:
                (Object e, StackTrace stack, EventSink<Result<T>> sink) {
                  sink.add(Failed(e is Failure ? e : const UnknownFailure()));
                },
          ),
        );
  } on Failure catch (f) {
    return Stream.value(Failed(f));
  } catch (_) {
    return Stream.value(const Failed(UnknownFailure()));
  }
}
