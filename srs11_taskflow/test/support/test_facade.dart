import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:taskflow/core/rest_client/rest_client.dart';
import 'package:taskflow/src/data/datasources/local/database/app_database.dart'
    show AppDatabase;
import 'package:taskflow/src/data/datasources/local/taskflow_local_datasource.dart';
import 'package:taskflow/src/data/datasources/remote/task_template_remote_datasource.dart';
import 'package:taskflow/src/data/repositories/taskflow_repository_impl.dart';
import 'package:taskflow/src/domain/repositories/taskflow_repository.dart';
import 'package:taskflow/src/domain/usecases/usecases.dart';
import 'package:taskflow/src/domain/usecases/task_rules.dart';
export 'package:taskflow/src/domain/entities/task_filter.dart';

/// Test-only adapter preserving SRS10 scenarios against SRS11 use cases.
class TestFacade {
  final AppDatabase db;
  TestFacade(this.db);
  late final client = MockClient((_) async => http.Response('[]', 200));
  late final remote = TaskTemplateRemoteDataSource(RestClient(client));
  late final local = TaskFlowLocalDataSource(db);
  late final repository = TaskFlowRepositoryImpl(local, remote);
  late final rules = TaskRules(repository);
  Future<List<Map<String, dynamic>>> query(
    String sql, [
    List<Object?> args = const [],
  ]) async => (await local.query(
    sql,
    args,
  )).map((dto) => Map<String, dynamic>.from(dto.fields)).toList();
  Future<int> saveUser(String name, String email, {int? id}) async =>
      (await SaveUser(repository, rules)(name, email, id: id)).getOrThrow();
  Future<void> deleteUser(int id) async =>
      (await DeleteUser(repository, rules)(id)).getOrThrow();
  Future<int> saveProject(
    String name,
    String description,
    String status, {
    int? id,
    int? completedAt,
  }) async => (await SaveProject(repository, rules)(
    name,
    description,
    status,
    id: id,
    completedAt: completedAt,
  )).getOrThrow();
  Future<void> deleteProject(int id) async =>
      (await DeleteProject(repository, rules)(id)).getOrThrow();
  Future<void> addMember(int project, int user, String role) async =>
      (await AddMember(repository, rules)(project, user, role)).getOrThrow();
  Future<void> changeRole(int project, int user, String role) async =>
      (await ChangeRole(repository, rules)(project, user, role)).getOrThrow();
  Future<void> removeMember(int project, int user) async =>
      (await RemoveMember(repository, rules)(project, user)).getOrThrow();
  Future<int> saveTask({
    int? id,
    required String title,
    required String description,
    required int project,
    required int assignee,
    required String priority,
    required String status,
    required DateTime deadline,
    required int actor,
  }) async => (await SaveTask(repository, rules)(
    id: id,
    title: title,
    description: description,
    project: project,
    assignee: assignee,
    priority: priority,
    status: status,
    deadline: deadline,
    actor: actor,
  )).getOrThrow();
  Future<void> setStatus(int id, String status, int actor) async =>
      (await SetTaskStatus(repository, rules)(id, status, actor)).getOrThrow();
  Future<void> undoStatus(int id, int actor) async =>
      (await UndoTaskStatus(repository, rules)(id, actor)).getOrThrow();
  Future<void> trashTask(int id) async =>
      (await TrashTask(repository, rules)(id)).getOrThrow();
  Future<void> restoreTask(int id) async =>
      (await RestoreTask(repository, rules)(id)).getOrThrow();
  Future<void> purgeTask(int id) async =>
      (await PurgeTask(repository, rules)(id)).getOrThrow();
  Future<void> toggleFavorite(int id) async =>
      (await ToggleFavorite(repository, rules)(id)).getOrThrow();
  Future<void> addComment(int task, int author, String body) async =>
      (await AddComment(repository, rules)(task, author, body)).getOrThrow();
  Future<void> deleteComment(int id, int actor) async =>
      (await DeleteComment(repository, rules)(id, actor)).getOrThrow();

  Future<void> attachFile(int task, String source, {Directory? storage}) async {
    final r = storage == null
        ? repository
        : TaskFlowRepositoryImpl(
            TaskFlowLocalDataSource(db, storageDirectory: () async => storage),
            remote,
          );
    (await AttachFile(r, TaskRules(r))(task, source)).getOrThrow();
  }

  Future<void> deleteAttachment(int id) async =>
      (await DeleteAttachment(repository, rules)(id)).getOrThrow();
  Future<List<User>> memberChoices(int project) async =>
      (await GetMemberChoices(repository, rules)(project)).getOrThrow();
  Future<Task> task(int id) async =>
      (await GetTask(repository, rules)(id)).getOrThrow();
  Future<List<TaskTemplate>> loadTemplates() async =>
      (await LoadTemplates(repository, rules)()).getOrThrow();
  Stream<List<User>> users() =>
      WatchUsers(repository)().map((r) => r.getOrThrow());
  Stream<List<Project>> projects() =>
      WatchProjects(repository)().map((r) => r.getOrThrow());
  Stream<List<ProjectMember>> members(int project) =>
      WatchMembers(repository)(project).map((r) => r.getOrThrow());
  Stream<List<Task>> tasks(TaskFilter filter) =>
      WatchTasks(repository)(filter).map((r) => r.getOrThrow());
  Stream<List<TaskCount>> taskCount(TaskFilter filter) =>
      WatchTaskCount(repository)(filter).map((r) => r.getOrThrow());
  Stream<List<Task>> taskDetails(int id) =>
      WatchTaskDetails(repository)(id).map((r) => r.getOrThrow());
  Stream<List<TaskHistory>> history(int id) =>
      WatchHistory(repository)(id).map((r) => r.getOrThrow());
  Stream<List<Comment>> comments(int id) =>
      WatchComments(repository)(id).map((r) => r.getOrThrow());
  Stream<List<Attachment>> attachments(int id) =>
      WatchAttachments(repository)(id).map((r) => r.getOrThrow());
  Stream<List<Totals>> totals() => WatchTotals(repository)(
    DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    ).millisecondsSinceEpoch,
  ).map((r) => r.getOrThrow());
  Stream<List<PriorityStat>> priorityStats() =>
      WatchPriorityStats(repository)().map((r) => r.getOrThrow());
  Stream<List<AssigneeStat>> assigneeStats() =>
      WatchAssigneeStats(repository)().map((r) => r.getOrThrow());
  Stream<List<ProjectStat>> projectStats() =>
      WatchProjectStats(repository)().map((r) => r.getOrThrow());
}
