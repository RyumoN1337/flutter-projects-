import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class LoadTemplates {
  final TaskFlowRepository repository;
  final TaskRules rules;
  LoadTemplates(this.repository, this.rules);
  Future<Result<List<TaskTemplate>>> call() => attempt(
    () => (() async {
      return repository.getTemplates();
    })(),
  );
}
