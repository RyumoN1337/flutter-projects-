import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchTasks {
  final TasksRepository repository;
  WatchTasks(this.repository);
  Stream<Result<List<Task>>> call(TaskFilter filter) =>
      observe(() => repository.watchTasks(filter));
}
