import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchMembers {
  final ProjectsRepository repository;
  WatchMembers(this.repository);
  Stream<Result<List<ProjectMember>>> call(int project) =>
      observe(() => repository.watchMembers(project));
}
