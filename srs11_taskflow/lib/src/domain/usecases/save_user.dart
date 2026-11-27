import '../../../core/errors/result.dart';
import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';
import 'task_rules.dart';

class SaveUser {
  final TaskFlowRepository repository;
  final TaskRules rules;
  SaveUser(this.repository, this.rules);
  Future<Result<int>> call(String name, String email, {int? id}) => attempt(
    () => repository.transaction(() async {
      rules.requiredText(name, 'Имя');
      email = email.trim().toLowerCase();
      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
        throw const ValidationFailure('Введите корректный email.');
      }
      if (await repository.emailExists(email, id ?? -1)) {
        throw const ValidationFailure('Этот email уже зарегистрирован.');
      }
      final old = id == null ? null : await repository.user(id);
      return repository.storeUser(
        User(
          id: id ?? 0,
          name: name.trim(),
          email: email,
          registeredAt: old?.registeredAt ?? rules.now,
        ),
      );
    }),
  );
}
