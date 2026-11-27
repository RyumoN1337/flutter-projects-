import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../rest_client/rest_client.dart';
import '../../src/data/datasources/local/database/app_database.dart';
import '../../src/data/datasources/local/taskflow_local_datasource.dart';
import '../../src/data/datasources/remote/task_template_remote_datasource.dart';
import '../../src/data/repositories/taskflow_repository_impl.dart';
import '../../src/domain/repositories/taskflow_repository.dart';
import '../../src/domain/usecases/usecases.dart';
import '../../src/domain/usecases/task_rules.dart';
import '../../src/presentation/bloc/app_cubit.dart';

final getIt = GetIt.instance;
Future<GetIt> configureDependencies({
  GetIt? container,
  AppDatabase? database,
  http.Client? client,
  Future<Directory> Function()? storageDirectory,
  DateTime Function()? clock,
}) async {
  final di = container ?? getIt;
  di.registerLazySingleton<AppDatabase>(
    () => database ?? AppDatabase.production(),
    dispose: (db) => db.close(),
  );
  di.registerLazySingleton<http.Client>(
    () => client ?? http.Client(),
    dispose: (client) => client.close(),
  );
  di.registerLazySingleton<RestClient>(() => RestClient(di()));
  di.registerLazySingleton<TaskFlowLocalDataSource>(
    () => TaskFlowLocalDataSource(di(), storageDirectory: storageDirectory),
  );
  di.registerLazySingleton<TaskTemplateRemoteDataSource>(
    () => TaskTemplateRemoteDataSource(di()),
  );
  di.registerLazySingleton<TaskFlowRepository>(
    () => TaskFlowRepositoryImpl(di(), di()),
  );
  di.registerLazySingleton<UsersRepository>(() => di<TaskFlowRepository>());
  di.registerLazySingleton<ProjectsRepository>(() => di<TaskFlowRepository>());
  di.registerLazySingleton<TasksRepository>(() => di<TaskFlowRepository>());
  di.registerLazySingleton<HistoryRepository>(() => di<TaskFlowRepository>());
  di.registerLazySingleton<CommentsRepository>(() => di<TaskFlowRepository>());
  di.registerLazySingleton<AttachmentsRepository>(
    () => di<TaskFlowRepository>(),
  );
  di.registerLazySingleton<DashboardRepository>(() => di<TaskFlowRepository>());
  di.registerLazySingleton<TemplatesRepository>(() => di<TaskFlowRepository>());
  di.registerLazySingleton<TaskRules>(() => TaskRules(di(), clock: clock));
  di.registerFactory<SaveUser>(() => SaveUser(di(), di()));
  di.registerFactory<DeleteUser>(() => DeleteUser(di(), di()));
  di.registerFactory<SaveProject>(() => SaveProject(di(), di()));
  di.registerFactory<DeleteProject>(() => DeleteProject(di(), di()));
  di.registerFactory<AddMember>(() => AddMember(di(), di()));
  di.registerFactory<ChangeRole>(() => ChangeRole(di(), di()));
  di.registerFactory<RemoveMember>(() => RemoveMember(di(), di()));
  di.registerFactory<SaveTask>(() => SaveTask(di(), di()));
  di.registerFactory<SetTaskStatus>(() => SetTaskStatus(di(), di()));
  di.registerFactory<UndoTaskStatus>(() => UndoTaskStatus(di(), di()));
  di.registerFactory<TrashTask>(() => TrashTask(di(), di()));
  di.registerFactory<RestoreTask>(() => RestoreTask(di(), di()));
  di.registerFactory<PurgeTask>(() => PurgeTask(di(), di()));
  di.registerFactory<ToggleFavorite>(() => ToggleFavorite(di(), di()));
  di.registerFactory<AddComment>(() => AddComment(di(), di()));
  di.registerFactory<DeleteComment>(() => DeleteComment(di(), di()));
  di.registerFactory<AttachFile>(() => AttachFile(di(), di()));
  di.registerFactory<DeleteAttachment>(() => DeleteAttachment(di(), di()));
  di.registerFactory<GetMemberChoices>(() => GetMemberChoices(di(), di()));
  di.registerFactory<GetTask>(() => GetTask(di(), di()));
  di.registerFactory<LoadTemplates>(() => LoadTemplates(di(), di()));
  di.registerFactory<WatchUsers>(() => WatchUsers(di<UsersRepository>()));
  di.registerFactory<WatchProjects>(
    () => WatchProjects(di<ProjectsRepository>()),
  );
  di.registerFactory<WatchMembers>(
    () => WatchMembers(di<ProjectsRepository>()),
  );
  di.registerFactory<WatchTasks>(() => WatchTasks(di<TasksRepository>()));
  di.registerFactory<WatchTaskCount>(
    () => WatchTaskCount(di<TasksRepository>()),
  );
  di.registerFactory<WatchTaskDetails>(
    () => WatchTaskDetails(di<TasksRepository>()),
  );
  di.registerFactory<WatchHistory>(() => WatchHistory(di<HistoryRepository>()));
  di.registerFactory<WatchComments>(
    () => WatchComments(di<CommentsRepository>()),
  );
  di.registerFactory<WatchAttachments>(
    () => WatchAttachments(di<AttachmentsRepository>()),
  );
  di.registerFactory<WatchTotals>(() => WatchTotals(di<DashboardRepository>()));
  di.registerFactory<WatchPriorityStats>(
    () => WatchPriorityStats(di<DashboardRepository>()),
  );
  di.registerFactory<WatchAssigneeStats>(
    () => WatchAssigneeStats(di<DashboardRepository>()),
  );
  di.registerFactory<WatchProjectStats>(
    () => WatchProjectStats(di<DashboardRepository>()),
  );
  di.registerFactory<AppCubit>(
    () => AppCubit(
      saveUserUseCase: di(),
      deleteUserUseCase: di(),
      saveProjectUseCase: di(),
      deleteProjectUseCase: di(),
      addMemberUseCase: di(),
      changeRoleUseCase: di(),
      removeMemberUseCase: di(),
      saveTaskUseCase: di(),
      setStatusUseCase: di(),
      undoStatusUseCase: di(),
      trashTaskUseCase: di(),
      restoreTaskUseCase: di(),
      purgeTaskUseCase: di(),
      toggleFavoriteUseCase: di(),
      addCommentUseCase: di(),
      deleteCommentUseCase: di(),
      attachFileUseCase: di(),
      deleteAttachmentUseCase: di(),
      memberChoicesUseCase: di(),
      taskUseCase: di(),
      loadTemplatesUseCase: di(),
      usersUseCase: di(),
      projectsUseCase: di(),
      membersUseCase: di(),
      tasksUseCase: di(),
      taskCountUseCase: di(),
      taskDetailsUseCase: di(),
      historyUseCase: di(),
      commentsUseCase: di(),
      attachmentsUseCase: di(),
      totalsUseCase: di(),
      priorityStatsUseCase: di(),
      assigneeStatsUseCase: di(),
      projectStatsUseCase: di(),
    ),
  );
  return di;
}
