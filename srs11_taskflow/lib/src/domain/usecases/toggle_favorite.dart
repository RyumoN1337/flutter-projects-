import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class ToggleFavorite {
  final TaskFlowRepository repository;
  final TaskRules rules;
  ToggleFavorite(this.repository, this.rules);
  Future<Result<void>> call(int id) => attempt(
    () => repository.transaction(() async {
      final old = await repository.task(id);
      await repository.storeTask(
        old.copyWith(isFavorite: !old.isFavorite, updatedAt: rules.now),
      );
    }),
  );
}
