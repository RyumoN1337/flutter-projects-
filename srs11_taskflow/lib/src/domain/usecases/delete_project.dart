import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class DeleteProject {
  final TaskFlowRepository repository;
  final TaskRules rules;
  DeleteProject(this.repository, this.rules);
  Future<Result<void>> call(int id) => attempt(
    () => repository.transaction(() async {
      await repository.project(id);
      await repository.removeProject(id);
    }),
  );
}
