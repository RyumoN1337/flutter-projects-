import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class DeleteAttachment {
  final TaskFlowRepository repository;
  final TaskRules rules;
  DeleteAttachment(this.repository, this.rules);
  Future<Result<void>> call(int id) => attempt(
    () => (() async {
      await repository.removeAttachment(id);
    })(),
  );
}
