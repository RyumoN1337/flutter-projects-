import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class RestoreTask {
  final TaskFlowRepository repository;
  final TaskRules rules;
  RestoreTask(this.repository, this.rules);
  Future<Result<void>> call(int id) => attempt(
    () => repository.transaction(() async {
      final old = await repository.task(id);
      await rules.assignment(
        old.projectId,
        old.assigneeId,
        old.deadline,
        old.status,
        id,
      );
      await repository.storeTask(
        old.copyWith(deletedAt: null, updatedAt: rules.now),
      );
    }),
  );
}
