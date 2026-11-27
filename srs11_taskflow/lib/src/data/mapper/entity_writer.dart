import '../../../models/record_dto.dart';
import '../../domain/entities/entities.dart';

class EntityWriter {
  static RecordDto user(User v) => RecordDto({
    'id': v.id,
    'name': v.name,
    'email': v.email,
    'registered_at': v.registeredAt,
  });
  static RecordDto project(Project v) => RecordDto({
    'id': v.id,
    'name': v.name,
    'description': v.description,
    'created_at': v.createdAt,
    'completed_at': v.completedAt,
    'status': v.status,
  });
  static RecordDto projectMember(ProjectMember v) => RecordDto({
    'project_id': v.projectId,
    'user_id': v.userId,
    'role': v.role,
  });
  static RecordDto task(Task v) => RecordDto({
    'id': v.id,
    'title': v.title,
    'description': v.description,
    'project_id': v.projectId,
    'assignee_id': v.assigneeId,
    'priority': v.priority,
    'status': v.status,
    'deadline': v.deadline,
    'created_at': v.createdAt,
    'updated_at': v.updatedAt,
    'deleted_at': v.deletedAt,
    'is_favorite': v.isFavorite ? 1 : 0,
  });
  static RecordDto comment(Comment v) => RecordDto({
    'id': v.id,
    'task_id': v.taskId,
    'author_id': v.authorId,
    'author_name': v.authorName,
    'body': v.body,
    'created_at': v.createdAt,
  });
  static RecordDto attachment(Attachment v) => RecordDto({
    'id': v.id,
    'task_id': v.taskId,
    'name': v.name,
    'local_path': v.localPath,
    'created_at': v.createdAt,
  });
  static RecordDto taskHistory(TaskHistory v) => RecordDto({
    'id': v.id,
    'task_id': v.taskId,
    'old_status': v.oldStatus,
    'new_status': v.newStatus,
    'actor_id': v.actorId,
    'actor_name': v.actorName,
    'kind': v.kind,
    'old_assignee_id': v.oldAssigneeId,
    'new_assignee_id': v.newAssigneeId,
    'undone': v.undone ? 1 : 0,
    'created_at': v.createdAt,
  });
}
