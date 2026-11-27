/// Internal Data transfer object. Never exposed to Presentation or Domain.
class RecordDto {
  final Map<String, Object?> fields;
  RecordDto(Map<String, Object?> fields) : fields = Map.unmodifiable(fields);
}
