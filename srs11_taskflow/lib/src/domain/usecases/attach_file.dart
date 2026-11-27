import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class AttachFile {
  final TaskFlowRepository repository;
  final TaskRules rules;
  AttachFile(this.repository, this.rules);
  Future<Result<void>> call(int task, String source) => attempt(
    () => (() async {
      await repository.task(task);
      await repository.attach(task, source, rules.now);
    })(),
  );
}
