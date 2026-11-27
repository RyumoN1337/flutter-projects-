import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchAssigneeStats {
  final DashboardRepository repository;
  WatchAssigneeStats(this.repository);
  Stream<Result<List<AssigneeStat>>> call() =>
      observe(() => repository.watchAssigneeStats());
}
