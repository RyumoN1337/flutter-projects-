import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchTaskCount {
  final TasksRepository repository;
  WatchTaskCount(this.repository);
  Stream<Result<List<TaskCount>>> call(TaskFilter filter) =>
      observe(() => repository.watchTaskCount(filter));
}
