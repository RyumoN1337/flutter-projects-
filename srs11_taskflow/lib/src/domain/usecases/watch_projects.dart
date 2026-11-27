import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchProjects {
  final ProjectsRepository repository;
  WatchProjects(this.repository);
  Stream<Result<List<Project>>> call() =>
      observe(() => repository.watchProjects());
}
