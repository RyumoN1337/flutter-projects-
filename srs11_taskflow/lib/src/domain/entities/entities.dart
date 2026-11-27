const _unchanged = Object();

class User {
  final int id;
  final String name;
  final String email;
  final int registeredAt;
  const User({
    this.id = 0,
    this.name = '',
    this.email = '',
    this.registeredAt = 0,
  });
  User copyWith({int? id, String? name, String? email, int? registeredAt}) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        registeredAt: registeredAt ?? this.registeredAt,
      );
}

class Project {
  final int id;
  final String name;
  final String description;
  final int createdAt;
  final int? completedAt;
  final String status;
  const Project({
    this.id = 0,
    this.name = '',
    this.description = '',
    this.createdAt = 0,
    this.completedAt,
    this.status = 'active',
  });
  Project copyWith({
    int? id,
    String? name,
    String? description,
    int? createdAt,
    Object? completedAt = _unchanged,
    String? status,
  }) => Project(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
    completedAt: identical(completedAt, _unchanged)
        ? this.completedAt
        : completedAt as int?,
    status: status ?? this.status,
  );
}

class ProjectMember {
  final int projectId;
  final int userId;
  final String role;
  final String name;
  final String email;
  const ProjectMember({
    this.projectId = 0,
    this.userId = 0,
    this.role = 'Member',
    this.name = '',
    this.email = '',
  });
  ProjectMember copyWith({
    int? projectId,
    int? userId,
    String? role,
    String? name,
    String? email,
  }) => ProjectMember(
    projectId: projectId ?? this.projectId,
    userId: userId ?? this.userId,
    role: role ?? this.role,
    name: name ?? this.name,
    email: email ?? this.email,
  );
}

class Task {
  final int id;
  final String title;
  final String description;
  final int projectId;
  final int? assigneeId;
  final String priority;
  final String status;
  final int deadline;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final bool isFavorite;
  final String projectName;
  final String? assigneeName;
  const Task({
    this.id = 0,
    this.title = '',
    this.description = '',
    this.projectId = 0,
    this.assigneeId,
    this.priority = 'medium',
    this.status = 'todo',
    this.deadline = 0,
    this.createdAt = 0,
    this.updatedAt = 0,
    this.deletedAt,
    this.isFavorite = false,
    this.projectName = '',
    this.assigneeName,
  });
  Task copyWith({
    int? id,
    String? title,
    String? description,
    int? projectId,
    Object? assigneeId = _unchanged,
    String? priority,
    String? status,
    int? deadline,
    int? createdAt,
    int? updatedAt,
    Object? deletedAt = _unchanged,
    bool? isFavorite,
    String? projectName,
    Object? assigneeName = _unchanged,
  }) => Task(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    projectId: projectId ?? this.projectId,
    assigneeId: identical(assigneeId, _unchanged)
        ? this.assigneeId
        : assigneeId as int?,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    deadline: deadline ?? this.deadline,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: identical(deletedAt, _unchanged)
        ? this.deletedAt
        : deletedAt as int?,
    isFavorite: isFavorite ?? this.isFavorite,
    projectName: projectName ?? this.projectName,
    assigneeName: identical(assigneeName, _unchanged)
        ? this.assigneeName
        : assigneeName as String?,
  );
}

class Comment {
  final int id;
  final int taskId;
  final int? authorId;
  final String authorName;
  final String body;
  final int createdAt;
  const Comment({
    this.id = 0,
    this.taskId = 0,
    this.authorId,
    this.authorName = '',
    this.body = '',
    this.createdAt = 0,
  });
  Comment copyWith({
    int? id,
    int? taskId,
    Object? authorId = _unchanged,
    String? authorName,
    String? body,
    int? createdAt,
  }) => Comment(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    authorId: identical(authorId, _unchanged)
        ? this.authorId
        : authorId as int?,
    authorName: authorName ?? this.authorName,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
  );
}

class Attachment {
  final int id;
  final int taskId;
  final String name;
  final String localPath;
  final int createdAt;
  const Attachment({
    this.id = 0,
    this.taskId = 0,
    this.name = '',
    this.localPath = '',
    this.createdAt = 0,
  });
  Attachment copyWith({
    int? id,
    int? taskId,
    String? name,
    String? localPath,
    int? createdAt,
  }) => Attachment(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    name: name ?? this.name,
    localPath: localPath ?? this.localPath,
    createdAt: createdAt ?? this.createdAt,
  );
}

class TaskHistory {
  final int id;
  final int taskId;
  final String? oldStatus;
  final String newStatus;
  final int? actorId;
  final String actorName;
  final String kind;
  final int? oldAssigneeId;
  final int? newAssigneeId;
  final bool undone;
  final int createdAt;
  const TaskHistory({
    this.id = 0,
    this.taskId = 0,
    this.oldStatus,
    this.newStatus = 'todo',
    this.actorId,
    this.actorName = '',
    this.kind = 'created',
    this.oldAssigneeId,
    this.newAssigneeId,
    this.undone = false,
    this.createdAt = 0,
  });
  TaskHistory copyWith({
    int? id,
    int? taskId,
    Object? oldStatus = _unchanged,
    String? newStatus,
    Object? actorId = _unchanged,
    String? actorName,
    String? kind,
    Object? oldAssigneeId = _unchanged,
    Object? newAssigneeId = _unchanged,
    bool? undone,
    int? createdAt,
  }) => TaskHistory(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    oldStatus: identical(oldStatus, _unchanged)
        ? this.oldStatus
        : oldStatus as String?,
    newStatus: newStatus ?? this.newStatus,
    actorId: identical(actorId, _unchanged) ? this.actorId : actorId as int?,
    actorName: actorName ?? this.actorName,
    kind: kind ?? this.kind,
    oldAssigneeId: identical(oldAssigneeId, _unchanged)
        ? this.oldAssigneeId
        : oldAssigneeId as int?,
    newAssigneeId: identical(newAssigneeId, _unchanged)
        ? this.newAssigneeId
        : newAssigneeId as int?,
    undone: undone ?? this.undone,
    createdAt: createdAt ?? this.createdAt,
  );
}

class Totals {
  final int projects;
  final int total;
  final int done;
  final int pending;
  final int overdue;
  const Totals({
    this.projects = 0,
    this.total = 0,
    this.done = 0,
    this.pending = 0,
    this.overdue = 0,
  });
  Totals copyWith({
    int? projects,
    int? total,
    int? done,
    int? pending,
    int? overdue,
  }) => Totals(
    projects: projects ?? this.projects,
    total: total ?? this.total,
    done: done ?? this.done,
    pending: pending ?? this.pending,
    overdue: overdue ?? this.overdue,
  );
}

class PriorityStat {
  final String priority;
  final int n;
  const PriorityStat({this.priority = 'medium', this.n = 0});
  PriorityStat copyWith({String? priority, int? n}) =>
      PriorityStat(priority: priority ?? this.priority, n: n ?? this.n);
}

class AssigneeStat {
  final int id;
  final String name;
  final int n;
  const AssigneeStat({this.id = 0, this.name = '', this.n = 0});
  AssigneeStat copyWith({int? id, String? name, int? n}) =>
      AssigneeStat(id: id ?? this.id, name: name ?? this.name, n: n ?? this.n);
}

class ProjectStat {
  final int id;
  final String name;
  final int total;
  final int done;
  final double percent;
  const ProjectStat({
    this.id = 0,
    this.name = '',
    this.total = 0,
    this.done = 0,
    this.percent = 0,
  });
  ProjectStat copyWith({
    int? id,
    String? name,
    int? total,
    int? done,
    double? percent,
  }) => ProjectStat(
    id: id ?? this.id,
    name: name ?? this.name,
    total: total ?? this.total,
    done: done ?? this.done,
    percent: percent ?? this.percent,
  );
}

class TaskCount {
  final int n;
  const TaskCount({this.n = 0});
  TaskCount copyWith({int? n}) => TaskCount(n: n ?? this.n);
}

class TaskTemplate {
  final int id;
  final String title;
  const TaskTemplate({this.id = 0, this.title = ''});
  TaskTemplate copyWith({int? id, String? title}) =>
      TaskTemplate(id: id ?? this.id, title: title ?? this.title);
}
