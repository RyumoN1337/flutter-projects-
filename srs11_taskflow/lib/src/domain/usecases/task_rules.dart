import '../../../core/errors/failure.dart';
import '../repositories/taskflow_repository.dart';

class TaskRules {
  final TaskFlowRepository repository;
  final DateTime Function() clock;
  TaskRules(this.repository, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  int get now => clock().millisecondsSinceEpoch;
  int date(DateTime d) =>
      DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
  void requiredText(String value, String label) {
    if (value.trim().isEmpty) {
      throw ValidationFailure('Заполните поле «$label».');
    }
  }

  static const statuses = {'todo', 'inProgress', 'done', 'cancelled'};
  static const priorities = {'low', 'medium', 'high', 'critical'};
  static const roles = {'Owner', 'Admin', 'Member'};
  void role(String value) {
    if (!roles.contains(value)) {
      throw const ValidationFailure('Некорректная роль.');
    }
  }

  Future<void> assignment(
    int project,
    int? user,
    int deadline,
    String status,
    int? excluded,
  ) async {
    if (user == null || !await repository.isMember(project, user)) {
      throw const ValidationFailure(
        'Исполнитель должен быть участником выбранного проекта.',
      );
    }
    if (status == 'done' || status == 'cancelled') return;
    if (await repository.pendingCount(user, deadline, excluded ?? -1) >= 3) {
      throw const ValidationFailure(
        'На эту дату у исполнителя уже есть три незавершённые задачи.',
      );
    }
  }

  Future<void> history(
    int task,
    int actor,
    String kind,
    String? oldStatus,
    String newStatus, {
    int? oldAssignee,
    int? newAssignee,
  }) async {
    final user = await repository.user(actor);
    await repository.insertHistory(
      TaskHistory(
        taskId: task,
        actorId: actor,
        actorName: user.name,
        kind: kind,
        oldStatus: oldStatus,
        newStatus: newStatus,
        oldAssigneeId: oldAssignee,
        newAssigneeId: newAssignee,
        createdAt: now,
      ),
    );
  }
}
