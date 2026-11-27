import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchProjectStats {
  final DashboardRepository repository;
  WatchProjectStats(this.repository);
  Stream<Result<List<ProjectStat>>> call() =>
      observe(() => repository.watchProjectStats());
}
