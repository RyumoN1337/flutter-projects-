import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchPriorityStats {
  final DashboardRepository repository;
  WatchPriorityStats(this.repository);
  Stream<Result<List<PriorityStat>>> call() =>
      observe(() => repository.watchPriorityStats());
}
