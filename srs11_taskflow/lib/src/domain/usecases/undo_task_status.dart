import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class UndoTaskStatus {
  final TaskFlowRepository repository;
  final TaskRules rules;
  UndoTaskStatus(this.repository, this.rules);
  Future<Result<void>> call(int id, int actor) => attempt(
    () => repository.transaction(() async {
      final event = await repository.lastStatusChange(id);
      if (event == null || event.undone || event.oldStatus == null) {
        throw const ValidationFailure('Нет изменения статуса для отмены.');
      }
      final old = await repository.task(id);
      if (old.deletedAt != null) {
        throw const ValidationFailure('Сначала восстановите задачу.');
      }
      await rules.assignment(
        old.projectId,
        old.assigneeId,
        old.deadline,
        event.oldStatus!,
        id,
      );
      await repository.storeTask(
        old.copyWith(status: event.oldStatus, updatedAt: rules.now),
      );
      await repository.markUndone(event.id);
      await rules.history(id, actor, 'undo', old.status, event.oldStatus!);
    }),
  );
}
