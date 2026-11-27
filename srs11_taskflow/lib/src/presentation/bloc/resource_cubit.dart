import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';

sealed class ResourceState<T> {
  const ResourceState();
}

final class Loading<T> extends ResourceState<T> {
  const Loading();
}

final class Loaded<T> extends ResourceState<T> {
  final List<T> items;
  const Loaded(this.items);
}

final class Empty<T> extends ResourceState<T> {
  const Empty();
}

final class ResourceError<T> extends ResourceState<T> {
  final Failure failure;
  const ResourceError(this.failure);
}

class ResourceCubit<T> extends Cubit<ResourceState<T>> {
  final Stream<Result<List<T>>> Function() loader;
  StreamSubscription<Result<List<T>>>? _subscription;
  bool _starting = false;
  int _generation = 0;
  ResourceCubit(this.loader) : super(Loading<T>());
  Future<void> load({bool force = false}) async {
    if (isClosed || _starting || (!force && _subscription != null)) return;
    _starting = true;
    final generation = ++_generation;
    await _subscription?.cancel();
    if (isClosed) {
      _starting = false;
      return;
    }
    emit(Loading<T>());
    try {
      _subscription = loader().listen(
        (result) {
          if (isClosed || generation != _generation) return;
          switch (result) {
            case Success<List<T>>(:final value):
              emit(
                value.isEmpty
                    ? Empty<T>()
                    : Loaded<T>(List.unmodifiable(value)),
              );
            case Failed<List<T>>(:final failure):
              emit(ResourceError<T>(failure));
          }
        },
        onError: (Object error) {
          if (!isClosed && generation == _generation) {
            emit(
              ResourceError<T>(
                error is Failure ? error : const UnknownFailure(),
              ),
            );
          }
        },
      );
    } catch (e) {
      if (!isClosed) {
        emit(ResourceError<T>(e is Failure ? e : const UnknownFailure()));
      }
    } finally {
      _starting = false;
    }
  }

  Future<List<T>> first() async {
    await load();
    List<T> unpack(ResourceState<T> current) => switch (current) {
      Loaded<T>(:final items) => items,
      Empty<T>() => <T>[],
      ResourceError<T>(:final failure) => throw failure,
      _ => throw const UnknownFailure(),
    };
    if (state is! Loading<T>) return unpack(state);
    return unpack(await stream.firstWhere((s) => s is! Loading<T>));
  }

  Future<void> refresh() => load(force: true);
  @override
  Future<void> close() async {
    ++_generation;
    await _subscription?.cancel();
    return super.close();
  }
}
