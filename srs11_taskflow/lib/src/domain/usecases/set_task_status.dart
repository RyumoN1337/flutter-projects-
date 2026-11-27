import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class SetTaskStatus {
  final TaskFlowRepository repository;
  final TaskRules rules;
  SetTaskStatus(this.repository, this.rules);
  Future<Result<void>> call(int id, String status, int actor) => attempt(
    () => repository.transaction(() async {
      if (!TaskRules.statuses.contains(status)) {
        throw const ValidationFailure('Неизвестный статус.');
      }
      final old = await repository.task(id);
      if (old.deletedAt != null) {
        throw const ValidationFailure('Сначала восстановите задачу.');
      }
      if (old.status == status) return;
      await rules.assignment(
        old.projectId,
        old.assigneeId,
        old.deadline,
        status,
        id,
      );
      await repository.storeTask(
        old.copyWith(status: status, updatedAt: rules.now),
      );
      await rules.history(id, actor, 'status', old.status, status);
    }),
  );
}
