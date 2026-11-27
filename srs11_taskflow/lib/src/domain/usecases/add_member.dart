import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class AddMember {
  final TaskFlowRepository repository;
  final TaskRules rules;
  AddMember(this.repository, this.rules);
  Future<Result<void>> call(int project, int user, String role) => attempt(
    () => repository.transaction(() async {
      rules.role(role);
      await repository.project(project);
      await repository.user(user);
      if (await repository.isMember(project, user)) {
        throw const ValidationFailure('Пользователь уже состоит в проекте.');
      }
      await repository.insertMember(
        ProjectMember(projectId: project, userId: user, role: role),
      );
    }),
  );
}
