import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/resource_cubit.dart';

class RowsView<T> extends StatefulWidget {
  final ResourceCubit<T> resource;
  final Widget Function(List<T>) builder;
  const RowsView({super.key, required this.resource, required this.builder});
  @override
  State<RowsView<T>> createState() => _RowsViewState<T>();
}

class _RowsViewState<T> extends State<RowsView<T>> {
  @override
  void initState() {
    super.initState();
    widget.resource.load();
  }

  @override
  void didUpdateWidget(covariant RowsView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resource != widget.resource) widget.resource.load();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ResourceCubit<T>, ResourceState<T>>(
        bloc: widget.resource,
        builder: (context, state) => switch (state) {
          Loading<T>() => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          ),
          ResourceError<T>(:final failure) => Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(failure.message),
                TextButton.icon(
                  onPressed: widget.resource.refresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Повторить'),
                ),
              ],
            ),
          ),
          Empty<T>() => widget.builder(const []),
          Loaded<T>(:final items) => widget.builder(items),
        },
      );
}
