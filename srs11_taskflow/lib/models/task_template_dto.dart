import '../src/data/datasources/data_exception.dart';

class TaskTemplateDto {
  final int id;
  final String title;
  const TaskTemplateDto(this.id, this.title);
  factory TaskTemplateDto.fromJson(Object? json) {
    if (json is! Map<String, dynamic> ||
        json['id'] is! int ||
        json['title'] is! String ||
        (json['title'] as String).trim().isEmpty) {
      throw const UnexpectedDataException();
    }
    return TaskTemplateDto(json['id'] as int, json['title'] as String);
  }
}
