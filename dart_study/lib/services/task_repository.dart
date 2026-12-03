import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/study_task.dart';

abstract class TaskRepository {
  Future<List<StudyTask>> load();
  Future<void> save(List<StudyTask> tasks);
}

// 1.5 List + Map, JSON; 1.6 Future, async/await, обработка ошибок в UI.
class LocalTaskRepository implements TaskRepository {
  final String userId;
  LocalTaskRepository(this.userId);
  String get _key => 'study_tasks_v1_$userId';

  @override
  Future<List<StudyTask>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      return [
        StudyTask(
          id: '1',
          title: 'Разобрать коллекции Dart',
          subject: 'Dart',
          priority: Priority.high,
        ),
        StudyTask(
          id: '2',
          title: 'Собрать экран приложения',
          subject: 'Flutter',
        ),
        StudyTask(
          id: '3',
          title: 'Повторить переменные и циклы',
          subject: 'Dart',
          done: true,
        ),
      ];
    }
    return (jsonDecode(raw) as List)
        .map((e) => StudyTask.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> save(List<StudyTask> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(
      _key,
      jsonEncode(tasks.map((e) => e.toJson()).toList()),
    );
    if (!ok) throw StateError('Не удалось сохранить задачи');
  }
}
