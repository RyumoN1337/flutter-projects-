import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class DeleteComment {
  final TaskFlowRepository repository;
  final TaskRules rules;
  DeleteComment(this.repository, this.rules);
  Future<Result<void>> call(int id, int actor) => attempt(
    () => repository.transaction(() async {
      final c = await repository.comment(id);
      if (c.authorId != actor) {
        throw const ValidationFailure(
          'Удалить комментарий может только его автор.',
        );
      }
      await repository.removeComment(id);
    }),
  );
}
