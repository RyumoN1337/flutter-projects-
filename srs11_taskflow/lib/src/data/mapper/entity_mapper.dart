import '../../../models/record_dto.dart';
import '../../domain/entities/entities.dart';

class EntityMapper {
  static User user(RecordDto dto) {
    final r = dto.fields;
    return User(
      id: r['id'] as int? ?? 0,
      name: r['name'] as String? ?? '',
      email: r['email'] as String? ?? '',
      registeredAt: r['registered_at'] as int? ?? 0,
    );
  }

  static Project project(RecordDto dto) {
    final r = dto.fields;
    return Project(
      id: r['id'] as int? ?? 0,
      name: r['name'] as String? ?? '',
      description: r['description'] as String? ?? '',
      createdAt: r['created_at'] as int? ?? 0,
      completedAt: r['completed_at'] as int?,
      status: r['status'] as String? ?? 'active',
    );
  }

  static ProjectMember projectMember(RecordDto dto) {
    final r = dto.fields;
    return ProjectMember(
      projectId: r['project_id'] as int? ?? 0,
      userId: r['user_id'] as int? ?? 0,
      role: r['role'] as String? ?? 'Member',
      name: r['name'] as String? ?? '',
      email: r['email'] as String? ?? '',
    );
  }

  static Task task(RecordDto dto) {
    final r = dto.fields;
    return Task(
      id: r['id'] as int? ?? 0,
      title: r['title'] as String? ?? '',
      description: r['description'] as String? ?? '',
      projectId: r['project_id'] as int? ?? 0,
      assigneeId: r['assignee_id'] as int?,
      priority: r['priority'] as String? ?? 'medium',
      status: r['status'] as String? ?? 'todo',
      deadline: r['deadline'] as int? ?? 0,
      createdAt: r['created_at'] as int? ?? 0,
      updatedAt: r['updated_at'] as int? ?? 0,
      deletedAt: r['deleted_at'] as int?,
      isFavorite: r['is_favorite'] == 1 || r['is_favorite'] == true,
      projectName: r['project_name'] as String? ?? '',
      assigneeName: r['assignee_name'] as String?,
    );
  }

  static Comment comment(RecordDto dto) {
    final r = dto.fields;
    return Comment(
      id: r['id'] as int? ?? 0,
      taskId: r['task_id'] as int? ?? 0,
      authorId: r['author_id'] as int?,
      authorName: r['author_name'] as String? ?? '',
      body: r['body'] as String? ?? '',
      createdAt: r['created_at'] as int? ?? 0,
    );
  }

  static Attachment attachment(RecordDto dto) {
    final r = dto.fields;
    return Attachment(
      id: r['id'] as int? ?? 0,
      taskId: r['task_id'] as int? ?? 0,
      name: r['name'] as String? ?? '',
      localPath: r['local_path'] as String? ?? '',
      createdAt: r['created_at'] as int? ?? 0,
    );
  }

  static TaskHistory taskHistory(RecordDto dto) {
    final r = dto.fields;
    return TaskHistory(
      id: r['id'] as int? ?? 0,
      taskId: r['task_id'] as int? ?? 0,
      oldStatus: r['old_status'] as String?,
      newStatus: r['new_status'] as String? ?? 'todo',
      actorId: r['actor_id'] as int?,
      actorName: r['actor_name'] as String? ?? '',
      kind: r['kind'] as String? ?? 'created',
      oldAssigneeId: r['old_assignee_id'] as int?,
      newAssigneeId: r['new_assignee_id'] as int?,
      undone: r['undone'] == 1 || r['undone'] == true,
      createdAt: r['created_at'] as int? ?? 0,
    );
  }

  static Totals totals(RecordDto dto) {
    final r = dto.fields;
    return Totals(
      projects: r['projects'] as int? ?? 0,
      total: r['total'] as int? ?? 0,
      done: r['done'] as int? ?? 0,
      pending: r['pending'] as int? ?? 0,
      overdue: r['overdue'] as int? ?? 0,
    );
  }

  static PriorityStat priorityStat(RecordDto dto) {
    final r = dto.fields;
    return PriorityStat(
      priority: r['priority'] as String? ?? 'medium',
      n: r['n'] as int? ?? 0,
    );
  }

  static AssigneeStat assigneeStat(RecordDto dto) {
    final r = dto.fields;
    return AssigneeStat(
      id: r['id'] as int? ?? 0,
      name: r['name'] as String? ?? '',
      n: r['n'] as int? ?? 0,
    );
  }

  static ProjectStat projectStat(RecordDto dto) {
    final r = dto.fields;
    return ProjectStat(
      id: r['id'] as int? ?? 0,
      name: r['name'] as String? ?? '',
      total: r['total'] as int? ?? 0,
      done: r['done'] as int? ?? 0,
      percent: (r['percent'] as num?)?.toDouble() ?? 0,
    );
  }

  static TaskCount taskCount(RecordDto dto) {
    final r = dto.fields;
    return TaskCount(n: r['n'] as int? ?? 0);
  }

  static TaskTemplate taskTemplate(RecordDto dto) {
    final r = dto.fields;
    return TaskTemplate(
      id: r['id'] as int? ?? 0,
      title: r['title'] as String? ?? '',
    );
  }
}
