import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class GetTask {
  final TaskFlowRepository repository;
  final TaskRules rules;
  GetTask(this.repository, this.rules);
  Future<Result<Task>> call(int id) => attempt(
    () => (() async {
      return repository.task(id);
    })(),
  );
}
