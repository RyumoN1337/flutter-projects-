import 'dart:async';

import '../../../models/record_dto.dart';
import '../../../core/errors/failure.dart';
import '../../domain/repositories/taskflow_repository.dart';
import '../datasources/local/taskflow_local_datasource.dart';
import '../datasources/remote/task_template_remote_datasource.dart';
import '../mapper/entity_mapper.dart';
import '../mapper/entity_writer.dart';
import '../mapper/failure_mapper.dart';

class TaskFlowRepositoryImpl implements TaskFlowRepository {
  final TaskFlowLocalDataSource local;
  final TaskTemplateRemoteDataSource remote;
  TaskFlowRepositoryImpl(this.local, this.remote);
  Future<T> guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw mapFailure(e);
    }
  }

  Stream<List<T>> mapped<T>(
    String sql,
    T Function(RecordDto) mapper, [
    List<Object?> args = const [],
  ]) {
    try {
      return local
          .watch(sql, args)
          .map((rows) => rows.map(mapper).toList())
          .transform(
            StreamTransformer<List<T>, List<T>>.fromHandlers(
              handleError:
                  (Object e, StackTrace stack, EventSink<List<T>> sink) {
                    sink.addError(mapFailure(e), stack);
                  },
            ),
          );
    } catch (e) {
      return Stream.error(mapFailure(e));
    }
  }

  Future<RecordDto> one(String table, int id) => guard(() async {
    final rows = await local.query('SELECT * FROM $table WHERE id=?', [id]);
    if (rows.isEmpty) {
      throw const ValidationFailure('Запись больше не существует.');
    }
    return rows.first;
  });
  Future<int> write(String sql, [List<Object?> args = const []]) =>
      guard(() => local.write(sql, args));
  @override
  Future<T> transaction<T>(Future<T> Function() action) =>
      guard(() => local.db.transaction(action));
  @override
  Stream<List<User>> watchUsers() => mapped(
    'SELECT * FROM users ORDER BY name COLLATE NOCASE',
    EntityMapper.user,
  );
  @override
  Future<User> user(int id) async => EntityMapper.user(await one('users', id));
  @override
  Future<bool> emailExists(String email, int exceptId) => guard(
    () async => (await local.query(
      'SELECT id FROM users WHERE email=? COLLATE NOCASE AND id<>?',
      [email, exceptId],
    )).isNotEmpty,
  );
  @override
  Future<int> storeUser(User value) =>
      guard(() => local.store('users', EntityWriter.user(value)));
  @override
  Future<bool> hasPendingTasks(int user, {int? project}) => guard(
    () async => (await local.query(
      "SELECT id FROM tasks WHERE assignee_id=? AND status IN ('todo','inProgress') ${project == null ? '' : 'AND project_id=?'} LIMIT 1",
      [user, ?project],
    )).isNotEmpty,
  );
  @override
  Future<void> removeUser(int id) async {
    await write('DELETE FROM users WHERE id=?', [id]);
  }

  @override
  Stream<List<Project>> watchProjects() => mapped(
    'SELECT * FROM projects ORDER BY created_at DESC',
    EntityMapper.project,
  );
  @override
  Stream<List<ProjectMember>> watchMembers(int project) => mapped(
    'SELECT m.*,u.name,u.email FROM project_members m JOIN users u ON u.id=m.user_id WHERE project_id=? ORDER BY u.name',
    EntityMapper.projectMember,
    [project],
  );
  @override
  Future<Project> project(int id) async =>
      EntityMapper.project(await one('projects', id));
  @override
  Future<int> storeProject(Project value) =>
      guard(() => local.store('projects', EntityWriter.project(value)));
  @override
  Future<void> removeProject(int id) async {
    await write('DELETE FROM projects WHERE id=?', [id]);
  }

  @override
  Future<bool> isMember(int project, int user) => guard(
    () async => (await local.query(
      'SELECT 1 FROM project_members WHERE project_id=? AND user_id=?',
      [project, user],
    )).isNotEmpty,
  );
  @override
  Future<List<User>> memberChoices(int project) => guard(
    () async => (await local.query(
      'SELECT u.* FROM users u JOIN project_members m ON m.user_id=u.id WHERE m.project_id=? ORDER BY name',
      [project],
    )).map(EntityMapper.user).toList(),
  );
  @override
  Future<void> insertMember(ProjectMember m) async {
    await write(
      'INSERT INTO project_members(project_id,user_id,role) VALUES(?,?,?)',
      [m.projectId, m.userId, m.role],
    );
  }

  @override
  Future<void> updateMember(ProjectMember m) async {
    await write(
      'UPDATE project_members SET role=? WHERE project_id=? AND user_id=?',
      [m.role, m.projectId, m.userId],
    );
  }

  @override
  Future<void> removeMember(int project, int user, int updatedAt) async {
    await write(
      'UPDATE tasks SET assignee_id=NULL,updated_at=? WHERE project_id=? AND assignee_id=?',
      [updatedAt, project, user],
    );
    await write(
      'DELETE FROM project_members WHERE project_id=? AND user_id=?',
      [project, user],
    );
  }

  (String, List<Object?>) filter(TaskFilter f) {
    final clauses = ['t.deleted_at IS ${f.trash ? 'NOT ' : ''}NULL'];
    final args = <Object?>[];
    for (final e in {
      'status': f.status,
      'priority': f.priority,
      'assignee_id': f.assignee,
      'project_id': f.project,
    }.entries) {
      if (e.value != null) {
        clauses.add('t.${e.key}=?');
        args.add(e.value);
      }
    }
    if (f.favoritesOnly) clauses.add('t.is_favorite=1');
    if (f.search.trim().isNotEmpty) {
      clauses.add(
        '(instr(lower(t.title),lower(?))>0 OR instr(lower(t.description),lower(?))>0)',
      );
      args.addAll([f.search.trim(), f.search.trim()]);
    }
    return (clauses.join(' AND '), args);
  }

  static const joinedTasks =
      'SELECT t.*,p.name AS project_name,u.name AS assignee_name FROM tasks t JOIN projects p ON p.id=t.project_id LEFT JOIN users u ON u.id=t.assignee_id';
  @override
  Stream<List<Task>> watchTasks(TaskFilter f) {
    final (where, args) = filter(f);
    final sort = f.sort == 'created_at' ? 'created_at' : 'deadline';
    return mapped(
      '$joinedTasks WHERE $where ORDER BY t.$sort ${f.ascending ? 'ASC' : 'DESC'},t.id LIMIT ? OFFSET ?',
      EntityMapper.task,
      [...args, f.pageSize, f.page * f.pageSize],
    );
  }

  @override
  Stream<List<TaskCount>> watchTaskCount(TaskFilter f) {
    final (where, args) = filter(f);
    return mapped(
      'SELECT COUNT(*) AS n FROM tasks t WHERE $where',
      EntityMapper.taskCount,
      args,
    );
  }

  @override
  Stream<List<Task>> watchTaskDetails(int id) =>
      mapped('$joinedTasks WHERE t.id=?', EntityMapper.task, [id]);
  @override
  Future<Task> task(int id) async => EntityMapper.task(await one('tasks', id));
  @override
  Future<int> storeTask(Task value) =>
      guard(() => local.store('tasks', EntityWriter.task(value)));
  @override
  Future<void> removeTask(int id) async {
    await write('DELETE FROM tasks WHERE id=?', [id]);
  }

  @override
  Future<int> pendingCount(int user, int deadline, int exceptId) => guard(
    () async =>
        (await local.query(
              "SELECT COUNT(*) AS n FROM tasks WHERE assignee_id=? AND deadline=? AND status IN ('todo','inProgress') AND deleted_at IS NULL AND id<>?",
              [user, deadline, exceptId],
            )).single.fields['n']
            as int,
  );
  @override
  Stream<List<TaskHistory>> watchHistory(int id) => mapped(
    'SELECT * FROM task_history WHERE task_id=? ORDER BY id DESC',
    EntityMapper.taskHistory,
    [id],
  );
  @override
  Future<void> insertHistory(TaskHistory value) => guard(() async {
    await local.store('task_history', EntityWriter.taskHistory(value));
  });
  @override
  Future<TaskHistory?> lastStatusChange(int id) => guard(() async {
    final rows = await local.query(
      "SELECT * FROM task_history WHERE task_id=? AND kind='status' ORDER BY id DESC LIMIT 1",
      [id],
    );
    return rows.isEmpty ? null : EntityMapper.taskHistory(rows.first);
  });
  @override
  Future<void> markUndone(int id) async {
    await write('UPDATE task_history SET undone=1 WHERE id=?', [id]);
  }

  @override
  Stream<List<Comment>> watchComments(int id) => mapped(
    'SELECT * FROM comments WHERE task_id=? ORDER BY id DESC',
    EntityMapper.comment,
    [id],
  );
  @override
  Future<Comment> comment(int id) async =>
      EntityMapper.comment(await one('comments', id));
  @override
  Future<void> insertComment(Comment value) => guard(() async {
    await local.store('comments', EntityWriter.comment(value));
  });
  @override
  Future<void> removeComment(int id) async {
    await write('DELETE FROM comments WHERE id=?', [id]);
  }

  @override
  Stream<List<Attachment>> watchAttachments(int id) => mapped(
    'SELECT * FROM attachments WHERE task_id=? ORDER BY id DESC',
    EntityMapper.attachment,
    [id],
  );
  @override
  Future<void> attach(int task, String source, int timestamp) =>
      guard(() => local.attach(task, source, timestamp));
  @override
  Future<void> removeAttachment(int id) =>
      guard(() => local.removeAttachment(id));
  @override
  Stream<List<Totals>> watchTotals(int today) => mapped(
    "SELECT (SELECT COUNT(*) FROM projects) AS projects,COUNT(*) AS total,COALESCE(SUM(status='done'),0) AS done,COALESCE(SUM(status IN ('todo','inProgress')),0) AS pending,COALESCE(SUM(status IN ('todo','inProgress') AND deadline<?),0) AS overdue FROM tasks WHERE deleted_at IS NULL",
    EntityMapper.totals,
    [today],
  );
  @override
  Stream<List<PriorityStat>> watchPriorityStats() => mapped(
    'SELECT priority,COUNT(*) AS n FROM tasks WHERE deleted_at IS NULL GROUP BY priority',
    EntityMapper.priorityStat,
  );
  @override
  Stream<List<AssigneeStat>> watchAssigneeStats() => mapped(
    'SELECT u.id,u.name,COUNT(t.id) AS n FROM users u LEFT JOIN tasks t ON t.assignee_id=u.id AND t.deleted_at IS NULL GROUP BY u.id ORDER BY n DESC,u.name',
    EntityMapper.assigneeStat,
  );
  @override
  Stream<List<ProjectStat>> watchProjectStats() => mapped(
    "SELECT p.id,p.name,COUNT(t.id) AS total,COALESCE(SUM(t.status='done'),0) AS done,CASE WHEN COUNT(t.id)=0 THEN 0.0 ELSE 100.0*SUM(t.status='done')/COUNT(t.id) END AS percent FROM projects p LEFT JOIN tasks t ON t.project_id=p.id AND t.deleted_at IS NULL GROUP BY p.id ORDER BY p.name",
    EntityMapper.projectStat,
  );
  @override
  Future<List<TaskTemplate>> getTemplates() => guard(
    () async => (await remote.getTemplates())
        .map((dto) => TaskTemplate(id: dto.id, title: dto.title))
        .toList(),
  );
}
