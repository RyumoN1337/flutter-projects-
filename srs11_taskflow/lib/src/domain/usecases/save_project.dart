import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class SaveProject {
  final TaskFlowRepository repository;
  final TaskRules rules;
  SaveProject(this.repository, this.rules);
  Future<Result<int>> call(
    String name,
    String description,
    String status, {
    int? id,
    int? completedAt,
  }) => attempt(
    () => repository.transaction(() async {
      rules.requiredText(name, 'Название');
      if (!{'active', 'completed', 'archived'}.contains(status)) {
        throw const ValidationFailure('Некорректный статус проекта.');
      }
      final old = id == null ? null : await repository.project(id);
      return repository.storeProject(
        Project(
          id: id ?? 0,
          name: name.trim(),
          description: description.trim(),
          status: status,
          createdAt: old?.createdAt ?? rules.now,
          completedAt: completedAt,
        ),
      );
    }),
  );
}
