int day(DateTime d) => DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
String dateText(dynamic value) {
  if (value == null) return '—';
  final d = DateTime.fromMillisecondsSinceEpoch(value as int);
  return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
}

String timeText(dynamic value) {
  final d = DateTime.fromMillisecondsSinceEpoch(value as int);
  return '${dateText(value)} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}:${d.second.toString().padLeft(2, '0')}';
}
