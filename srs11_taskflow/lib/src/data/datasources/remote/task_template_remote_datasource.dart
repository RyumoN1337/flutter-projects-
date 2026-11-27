import '../../../../core/rest_client/rest_client.dart';
import '../../../../models/task_template_dto.dart';
import '../data_exception.dart';

class TaskTemplateRemoteDataSource {
  final RestClient client;
  TaskTemplateRemoteDataSource(this.client);
  Future<List<TaskTemplateDto>> getTemplates() async {
    final json = await client.get('todos?_limit=20');
    if (json is! List) throw const UnexpectedDataException();
    return json.map(TaskTemplateDto.fromJson).toList();
  }
}
