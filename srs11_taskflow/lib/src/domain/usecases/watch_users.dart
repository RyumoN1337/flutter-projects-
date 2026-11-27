import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchUsers {
  final UsersRepository repository;
  WatchUsers(this.repository);
  Stream<Result<List<User>>> call() => observe(() => repository.watchUsers());
}
