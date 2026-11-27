import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class GetMemberChoices {
  final TaskFlowRepository repository;
  final TaskRules rules;
  GetMemberChoices(this.repository, this.rules);
  Future<Result<List<User>>> call(int project) => attempt(
    () => (() async {
      return repository.memberChoices(project);
    })(),
  );
}
