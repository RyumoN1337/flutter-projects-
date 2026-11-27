import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class RemoveMember {
  final TaskFlowRepository repository;
  final TaskRules rules;
  RemoveMember(this.repository, this.rules);
  Future<Result<void>> call(int project, int user) => attempt(
    () => repository.transaction(() async {
      if (await repository.hasPendingTasks(user, project: project)) {
        throw const ValidationFailure(
          'Сначала переназначьте незавершённые задачи участника.',
        );
      }
      await repository.removeMember(project, user, rules.now);
    }),
  );
}
