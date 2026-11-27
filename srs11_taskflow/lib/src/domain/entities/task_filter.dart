class TaskFilter {
  final String search, sort;
  final String? status, priority;
  final int? assignee, project;
  final bool trash, ascending, favoritesOnly;
  final int page, pageSize;
  const TaskFilter({
    this.search = '',
    this.sort = 'deadline',
    this.status,
    this.priority,
    this.assignee,
    this.project,
    this.trash = false,
    this.favoritesOnly = false,
    this.ascending = true,
    this.page = 0,
    this.pageSize = 25,
  });
  String get key =>
      '$search|$sort|$status|$priority|$assignee|$project|$trash|$ascending|$favoritesOnly|$page|$pageSize';
}
