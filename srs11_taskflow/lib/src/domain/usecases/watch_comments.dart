import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchComments {
  final CommentsRepository repository;
  WatchComments(this.repository);
  Stream<Result<List<Comment>>> call(int id) =>
      observe(() => repository.watchComments(id));
}
