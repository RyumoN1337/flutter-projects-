import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class PurgeTask {
  final TaskFlowRepository repository;
  final TaskRules rules;
  PurgeTask(this.repository, this.rules);
  Future<Result<void>> call(int id) => attempt(
    () => repository.transaction(() async {
      final old = await repository.task(id);
      if (old.deletedAt == null) {
        throw const ValidationFailure(
          'Окончательное удаление доступно только из корзины.',
        );
      }
      await repository.removeTask(id);
    }),
  );
}
