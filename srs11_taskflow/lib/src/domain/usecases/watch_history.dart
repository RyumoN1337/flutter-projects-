import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchHistory {
  final HistoryRepository repository;
  WatchHistory(this.repository);
  Stream<Result<List<TaskHistory>>> call(int id) =>
      observe(() => repository.watchHistory(id));
}
