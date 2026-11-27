import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../domain/entities/entities.dart';
import '../../domain/entities/task_filter.dart';
import '../../domain/usecases/usecases.dart';
import 'resource_cubit.dart';
export '../../domain/entities/entities.dart';
export '../../domain/entities/task_filter.dart';

class AppViewState {
  final int revision, section, page;
  final int? actor, project, assignee;
  final String search, sort;
  final String? status, priority;
  final bool ascending, favoritesOnly;
  const AppViewState({
    this.revision = 0,
    this.section = 0,
    this.page = 0,
    this.actor,
    this.project,
    this.assignee,
    this.search = '',
    this.sort = 'deadline',
    this.status,
    this.priority,
    this.ascending = true,
    this.favoritesOnly = false,
  });
}

class AppCubit extends Cubit<AppViewState> {
  final SaveUser saveUserUseCase;
  final DeleteUser deleteUserUseCase;
  final SaveProject saveProjectUseCase;
  final DeleteProject deleteProjectUseCase;
  final AddMember addMemberUseCase;
  final ChangeRole changeRoleUseCase;
  final RemoveMember removeMemberUseCase;
  final SaveTask saveTaskUseCase;
  final SetTaskStatus setStatusUseCase;
  final UndoTaskStatus undoStatusUseCase;
  final TrashTask trashTaskUseCase;
  final RestoreTask restoreTaskUseCase;
  final PurgeTask purgeTaskUseCase;
  final ToggleFavorite toggleFavoriteUseCase;
  final AddComment addCommentUseCase;
  final DeleteComment deleteCommentUseCase;
  final AttachFile attachFileUseCase;
  final DeleteAttachment deleteAttachmentUseCase;
  final GetMemberChoices memberChoicesUseCase;
  final GetTask taskUseCase;
  final LoadTemplates loadTemplatesUseCase;
  final WatchUsers usersUseCase;
  final WatchProjects projectsUseCase;
  final WatchMembers membersUseCase;
  final WatchTasks tasksUseCase;
  final WatchTaskCount taskCountUseCase;
  final WatchTaskDetails taskDetailsUseCase;
  final WatchHistory historyUseCase;
  final WatchComments commentsUseCase;
  final WatchAttachments attachmentsUseCase;
  final WatchTotals totalsUseCase;
  final WatchPriorityStats priorityStatsUseCase;
  final WatchAssigneeStats assigneeStatsUseCase;
  final WatchProjectStats projectStatsUseCase;
  AppCubit({
    required this.saveUserUseCase,
    required this.deleteUserUseCase,
    required this.saveProjectUseCase,
    required this.deleteProjectUseCase,
    required this.addMemberUseCase,
    required this.changeRoleUseCase,
    required this.removeMemberUseCase,
    required this.saveTaskUseCase,
    required this.setStatusUseCase,
    required this.undoStatusUseCase,
    required this.trashTaskUseCase,
    required this.restoreTaskUseCase,
    required this.purgeTaskUseCase,
    required this.toggleFavoriteUseCase,
    required this.addCommentUseCase,
    required this.deleteCommentUseCase,
    required this.attachFileUseCase,
    required this.deleteAttachmentUseCase,
    required this.memberChoicesUseCase,
    required this.taskUseCase,
    required this.loadTemplatesUseCase,
    required this.usersUseCase,
    required this.projectsUseCase,
    required this.membersUseCase,
    required this.tasksUseCase,
    required this.taskCountUseCase,
    required this.taskDetailsUseCase,
    required this.historyUseCase,
    required this.commentsUseCase,
    required this.attachmentsUseCase,
    required this.totalsUseCase,
    required this.priorityStatsUseCase,
    required this.assigneeStatsUseCase,
    required this.projectStatsUseCase,
  }) : super(const AppViewState());

  int section = 0, page = 0;
  int? actor, project, assignee;
  String search = '', sort = 'deadline';
  String? status, priority;
  bool ascending = true, favoritesOnly = false;
  Timer? _searchTimer;
  Timer? _dayTimer;
  final Map<String, dynamic> _resources = {};
  final Map<String, Future<dynamic>> _commands = {};
  TaskFilter get filter => TaskFilter(
    search: search,
    sort: sort,
    status: status,
    priority: priority,
    assignee: assignee,
    project: project,
    trash: section == 4,
    ascending: ascending,
    page: page,
    favoritesOnly: favoritesOnly,
  );
  int requireActor() {
    if (actor == null) {
      throw const ValidationFailure(
        'Выберите действующего пользователя в верхней панели.',
      );
    }
    return actor!;
  }

  void update(void Function() change, {bool resetPage = true}) {
    change();
    if (resetPage) page = 0;
    emit(
      AppViewState(
        revision: state.revision + 1,
        section: section,
        page: page,
        actor: actor,
        project: project,
        assignee: assignee,
        search: search,
        sort: sort,
        status: status,
        priority: priority,
        ascending: ascending,
        favoritesOnly: favoritesOnly,
      ),
    );
  }

  void setSearch(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 350), () {
      if (!isClosed) update(() => search = value);
    });
  }

  void showTasks({int? forProject, int? forUser}) {
    _searchTimer?.cancel();
    update(() {
      section = 2;
      project = forProject;
      assignee = forUser;
      search = '';
      status = null;
      priority = null;
      favoritesOnly = false;
    });
  }

  ResourceCubit<T> cached<T>(String key, ResourceCubit<T> Function() create) =>
      _resources.putIfAbsent(key, create) as ResourceCubit<T>;
  Future<T> command<T>(String key, Future<T> Function() run) async {
    final running = _commands[key];
    if (running != null) return await running as T;
    final future = run();
    _commands[key] = future;
    try {
      return await future;
    } finally {
      _commands.remove(key);
    }
  }

  Future<void> refresh() async {
    await Future.wait(
      _resources.values.map((c) => (c as ResourceCubit).refresh()),
    );
  }

  @override
  Future<void> close() async {
    _searchTimer?.cancel();
    _dayTimer?.cancel();
    for (final entry in _resources.entries) {
      final c = entry.value;
      await (c as ResourceCubit).close();
    }
    return super.close();
  }

  Future<int> saveUser(String name, String email, {int? id}) => command(
    'saveUser:$id',
    () async => (await saveUserUseCase(name, email, id: id)).getOrThrow(),
  );
  Future<void> deleteUser(int id) => command(
    'deleteUser:$id',
    () async => (await deleteUserUseCase(id)).getOrThrow(),
  );
  Future<int> saveProject(
    String name,
    String description,
    String status, {
    int? id,
    int? completedAt,
  }) => command(
    'saveProject:$id',
    () async => (await saveProjectUseCase(
      name,
      description,
      status,
      id: id,
      completedAt: completedAt,
    )).getOrThrow(),
  );
  Future<void> deleteProject(int id) => command(
    'deleteProject:$id',
    () async => (await deleteProjectUseCase(id)).getOrThrow(),
  );
  Future<void> addMember(int project, int user, String role) => command(
    'addMember',
    () async => (await addMemberUseCase(project, user, role)).getOrThrow(),
  );
  Future<void> changeRole(int project, int user, String role) => command(
    'changeRole',
    () async => (await changeRoleUseCase(project, user, role)).getOrThrow(),
  );
  Future<void> removeMember(int project, int user) => command(
    'removeMember',
    () async => (await removeMemberUseCase(project, user)).getOrThrow(),
  );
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
  }) => command(
    'saveTask:$id',
    () async => (await saveTaskUseCase(
      id: id,
      title: title,
      description: description,
      project: project,
      assignee: assignee,
      priority: priority,
      status: status,
      deadline: deadline,
      actor: actor,
    )).getOrThrow(),
  );
  Future<void> setStatus(int id, String status, int actor) => command(
    'setStatus:$id',
    () async => (await setStatusUseCase(id, status, actor)).getOrThrow(),
  );
  Future<void> undoStatus(int id, int actor) => command(
    'undoStatus:$id',
    () async => (await undoStatusUseCase(id, actor)).getOrThrow(),
  );
  Future<void> trashTask(int id) => command(
    'trashTask:$id',
    () async => (await trashTaskUseCase(id)).getOrThrow(),
  );
  Future<void> restoreTask(int id) => command(
    'restoreTask:$id',
    () async => (await restoreTaskUseCase(id)).getOrThrow(),
  );
  Future<void> purgeTask(int id) => command(
    'purgeTask:$id',
    () async => (await purgeTaskUseCase(id)).getOrThrow(),
  );
  Future<void> toggleFavorite(int id) => command(
    'toggleFavorite:$id',
    () async => (await toggleFavoriteUseCase(id)).getOrThrow(),
  );
  Future<void> addComment(int task, int author, String body) => command(
    'addComment',
    () async => (await addCommentUseCase(task, author, body)).getOrThrow(),
  );
  Future<void> deleteComment(int id, int actor) => command(
    'deleteComment:$id',
    () async => (await deleteCommentUseCase(id, actor)).getOrThrow(),
  );
  Future<void> attachFile(int task, String source) => command(
    'attachFile',
    () async => (await attachFileUseCase(task, source)).getOrThrow(),
  );
  Future<void> deleteAttachment(int id) => command(
    'deleteAttachment:$id',
    () async => (await deleteAttachmentUseCase(id)).getOrThrow(),
  );
  Future<List<User>> memberChoices(int project) => command(
    'memberChoices',
    () async => (await memberChoicesUseCase(project)).getOrThrow(),
  );
  Future<Task> task(int id) =>
      command('task:$id', () async => (await taskUseCase(id)).getOrThrow());
  ResourceCubit<User> users() =>
      cached('users', () => ResourceCubit(() => usersUseCase()));
  ResourceCubit<Project> projects() =>
      cached('projects', () => ResourceCubit(() => projectsUseCase()));
  ResourceCubit<ProjectMember> members(int project) => cached(
    'members:$project',
    () => ResourceCubit(() => membersUseCase(project)),
  );
  ResourceCubit<Task> tasks(TaskFilter filter) => cached(
    'tasks:${filter.key}',
    () => ResourceCubit(() => tasksUseCase(filter)),
  );
  ResourceCubit<TaskCount> taskCount(TaskFilter filter) => cached(
    'taskCount:${filter.key}',
    () => ResourceCubit(() => taskCountUseCase(filter)),
  );
  ResourceCubit<Task> taskDetails(int id) => cached(
    'taskDetails:$id',
    () => ResourceCubit(() => taskDetailsUseCase(id)),
  );
  ResourceCubit<TaskHistory> history(int id) =>
      cached('history:$id', () => ResourceCubit(() => historyUseCase(id)));
  ResourceCubit<Comment> comments(int id) =>
      cached('comments:$id', () => ResourceCubit(() => commentsUseCase(id)));
  ResourceCubit<Attachment> attachments(int id) => cached(
    'attachments:$id',
    () => ResourceCubit(() => attachmentsUseCase(id)),
  );

  ResourceCubit<Totals> totals() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _dayTimer ??= Timer.periodic(const Duration(minutes: 1), (_) {
      final current = DateTime.now();
      if (current.day != today.day && !isClosed) {
        _dayTimer?.cancel();
        _dayTimer = null;
        update(() {}, resetPage: false);
      }
    });
    return cached(
      'totals:${today.millisecondsSinceEpoch}',
      () => ResourceCubit(() => totalsUseCase(today.millisecondsSinceEpoch)),
    );
  }

  ResourceCubit<PriorityStat> priorityStats() => cached(
    'priorityStats',
    () => ResourceCubit(() => priorityStatsUseCase()),
  );
  ResourceCubit<AssigneeStat> assigneeStats() => cached(
    'assigneeStats',
    () => ResourceCubit(() => assigneeStatsUseCase()),
  );
  ResourceCubit<ProjectStat> projectStats() =>
      cached('projectStats', () => ResourceCubit(() => projectStatsUseCase()));
  ResourceCubit<TaskTemplate> templates() => cached(
    'templates',
    () => ResourceCubit(() => loadTemplatesUseCase().asStream()),
  );
}
