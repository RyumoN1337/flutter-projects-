import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class AddComment {
  final TaskFlowRepository repository;
  final TaskRules rules;
  AddComment(this.repository, this.rules);
  Future<Result<void>> call(int task, int author, String body) => attempt(
    () => repository.transaction(() async {
      rules.requiredText(body, 'Комментарий');
      final user = await repository.user(author);
      await repository.task(task);
      await repository.insertComment(
        Comment(
          taskId: task,
          authorId: author,
          authorName: user.name,
          body: body.trim(),
          createdAt: rules.now,
        ),
      );
    }),
  );
}
