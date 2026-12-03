enum Priority { low, normal, high }

// 1.4: абстракция, наследование, инкапсуляция и полиморфизм.
abstract class StudyItem {
  String get title;
  String get summary;
}

class StudyTask extends StudyItem {
  final String id;
  @override
  final String title;
  final String subject;
  final Priority priority;
  final bool done;

  StudyTask({
    required this.id,
    required this.title,
    required this.subject,
    this.priority = Priority.normal,
    this.done = false,
  });

  @override
  String get summary => '$subject • ${done ? "Выполнено" : "В работе"}';

  StudyTask copyWith({
    String? title,
    String? subject,
    Priority? priority,
    bool? done,
  }) => StudyTask(
    id: id,
    title: title ?? this.title,
    subject: subject ?? this.subject,
    priority: priority ?? this.priority,
    done: done ?? this.done,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subject': subject,
    'priority': priority.name,
    'done': done,
  };

  factory StudyTask.fromJson(Map<String, dynamic> json) => StudyTask(
    id: json['id'] as String,
    title: json['title'] as String,
    subject: json['subject'] as String,
    priority: Priority.values.byName(json['priority'] as String),
    done: json['done'] as bool,
  );
}
