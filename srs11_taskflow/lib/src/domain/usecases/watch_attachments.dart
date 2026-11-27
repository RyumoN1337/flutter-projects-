import '../../../core/errors/result.dart';
import '../repositories/taskflow_repository.dart';
import 'observe.dart';

class WatchAttachments {
  final AttachmentsRepository repository;
  WatchAttachments(this.repository);
  Stream<Result<List<Attachment>>> call(int id) =>
      observe(() => repository.watchAttachments(id));
}
