import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchTaskDetails {
  final TasksRepository repository;
  WatchTaskDetails(this.repository);
  Stream<Result<List<Task>>> call(int id) =>
      observe(() => repository.watchTaskDetails(id));
}
