import '../entities/entities.dart';
import '../entities/task_filter.dart';
export '../entities/entities.dart';
export '../entities/task_filter.dart';

abstract interface class UsersRepository {
  Stream<List<User>> watchUsers();
  Future<User> user(int id);
  Future<bool> emailExists(String email, int exceptId);
  Future<int> storeUser(User value);
  Future<bool> hasPendingTasks(int user, {int? project});
  Future<void> removeUser(int id);
}

abstract interface class ProjectsRepository {
  Stream<List<Project>> watchProjects();
  Stream<List<ProjectMember>> watchMembers(int project);
  Future<Project> project(int id);
  Future<int> storeProject(Project value);
  Future<void> removeProject(int id);
  Future<bool> isMember(int project, int user);
  Future<List<User>> memberChoices(int project);
  Future<void> insertMember(ProjectMember value);
  Future<void> updateMember(ProjectMember value);
  Future<void> removeMember(int project, int user, int updatedAt);
}

abstract interface class TasksRepository {
  Stream<List<Task>> watchTasks(TaskFilter filter);
  Stream<List<TaskCount>> watchTaskCount(TaskFilter filter);
  Stream<List<Task>> watchTaskDetails(int id);
  Future<Task> task(int id);
  Future<int> storeTask(Task value);
  Future<void> removeTask(int id);
  Future<int> pendingCount(int user, int deadline, int exceptId);
}

abstract interface class HistoryRepository {
  Stream<List<TaskHistory>> watchHistory(int task);
  Future<void> insertHistory(TaskHistory value);
  Future<TaskHistory?> lastStatusChange(int task);
  Future<void> markUndone(int history);
}

abstract interface class CommentsRepository {
  Stream<List<Comment>> watchComments(int task);
  Future<Comment> comment(int id);
  Future<void> insertComment(Comment value);
  Future<void> removeComment(int id);
}

abstract interface class AttachmentsRepository {
  Stream<List<Attachment>> watchAttachments(int task);
  Future<void> attach(int task, String source, int timestamp);
  Future<void> removeAttachment(int id);
}

abstract interface class DashboardRepository {
  Stream<List<Totals>> watchTotals(int today);
  Stream<List<PriorityStat>> watchPriorityStats();
  Stream<List<AssigneeStat>> watchAssigneeStats();
  Stream<List<ProjectStat>> watchProjectStats();
}

abstract interface class TemplatesRepository {
  Future<List<TaskTemplate>> getTemplates();
}

abstract interface class TaskFlowRepository
    implements
        UsersRepository,
        ProjectsRepository,
        TasksRepository,
        HistoryRepository,
        CommentsRepository,
        AttachmentsRepository,
        DashboardRepository,
        TemplatesRepository {
  Future<T> transaction<T>(Future<T> Function() action);
}
