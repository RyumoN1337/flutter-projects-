import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class DeleteUser {
  final TaskFlowRepository repository;
  final TaskRules rules;
  DeleteUser(this.repository, this.rules);
  Future<Result<void>> call(int id) => attempt(
    () => repository.transaction(() async {
      await repository.user(id);
      if (await repository.hasPendingTasks(id)) {
        throw const ValidationFailure(
          'У пользователя есть незавершённые задачи, в том числе в корзине.',
        );
      }
      await repository.removeUser(id);
    }),
  );
}
