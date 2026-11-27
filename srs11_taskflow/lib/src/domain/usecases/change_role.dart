import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class ChangeRole {
  final TaskFlowRepository repository;
  final TaskRules rules;
  ChangeRole(this.repository, this.rules);
  Future<Result<void>> call(int project, int user, String role) => attempt(
    () => repository.transaction(() async {
      rules.role(role);
      if (!await repository.isMember(project, user)) {
        throw const ValidationFailure('Участник не найден.');
      }
      await repository.updateMember(
        ProjectMember(projectId: project, userId: user, role: role),
      );
    }),
  );
}
