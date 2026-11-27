import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class SaveTask {
  final TaskFlowRepository repository;
  final TaskRules rules;
  SaveTask(this.repository, this.rules);
  Future<Result<int>> call({
    int? id,
    required String title,
    required String description,
    required int project,
    required int assignee,
    required String priority,
    required String status,
    required DateTime deadline,
    required int actor,
  }) => attempt(
    () => repository.transaction(() async {
      rules.requiredText(title, 'Название');
      if (!TaskRules.statuses.contains(status) ||
          !TaskRules.priorities.contains(priority)) {
        throw const ValidationFailure('Некорректный статус или приоритет.');
      }
      await repository.project(project);
      await repository.user(actor);
      final date = rules.date(deadline);
      await rules.assignment(project, assignee, date, status, id);
      final old = id == null ? null : await repository.task(id);
      final value = Task(
        id: id ?? 0,
        title: title.trim(),
        description: description.trim(),
        projectId: project,
        assigneeId: assignee,
        priority: priority,
        status: status,
        deadline: date,
        createdAt: old?.createdAt ?? rules.now,
        updatedAt: rules.now,
        deletedAt: old?.deletedAt,
        isFavorite: old?.isFavorite ?? false,
      );
      final saved = await repository.storeTask(value);
      if (old == null) {
        await rules.history(
          saved,
          actor,
          'created',
          null,
          status,
          newAssignee: assignee,
        );
      } else {
        if (old.status != status) {
          await rules.history(saved, actor, 'status', old.status, status);
        }
        if (old.assigneeId != assignee || old.projectId != project) {
          await rules.history(
            saved,
            actor,
            'assignment',
            old.status,
            status,
            oldAssignee: old.assigneeId,
            newAssignee: assignee,
          );
        }
      }
      return saved;
    }),
  );
}
