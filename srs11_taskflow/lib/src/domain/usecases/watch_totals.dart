import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchTotals {
  final DashboardRepository repository;
  WatchTotals(this.repository);
  Stream<Result<List<Totals>>> call(int today) =>
      observe(() => repository.watchTotals(today));
}
