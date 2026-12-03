import 'dart:async';
import '../models/study_task.dart';

class Lesson {
  final String number, title, explanation, code;
  final Future<String> Function() run;
  const Lesson(this.number, this.title, this.explanation, this.code, this.run);
}

final lessons = <Lesson>[
  Lesson(
    '1.1',
    'Кроссплатформенная разработка',
    'Dart — язык, Flutter — UI-фреймворк. Один набор виджетов и бизнес-логики используется на разных платформах. В проект включены Android и Web. Для iOS нужен macOS с Xcode.',
    'void main() {\n  runApp(const StudyApp());\n}',
    () async =>
        'Общий код: lib/\nAndroid: android/\nБраузер: web/\nТочка входа: main()',
  ),
  Lesson(
    '1.2',
    'Переменные, ветвления, циклы',
    'Типы int, double, String, bool; final и изменяемые переменные. Ветвление оценивает результат, цикл суммирует баллы. В планировщике эти конструкции управляют состоянием задач.',
    'final scores = <int>[70, 85, 95];\nint total = 0;\nfor (final score in scores) {\n  total += score;\n}\nfinal average = total / scores.length;\nfinal passed = average >= 50;',
    () async {
      final scores = <int>[70, 85, 95];
      int total = 0;
      for (final score in scores) {
        total += score;
      }
      final average = total / scores.length;
      String status;
      if (average >= 50) {
        status = 'Зачёт';
      } else {
        status = 'Нужна подготовка';
      }
      return 'Баллы: $scores\nСумма: $total\nСреднее: ${average.toStringAsFixed(2)}\n$status';
    },
  ),
  Lesson(
    '1.3',
    'Функциональное программирование',
    'Функции можно передавать как значения. where фильтрует, map преобразует, fold сворачивает коллекцию. Исходный список при этом не меняется. Так же считаются показатели на главном экране.',
    'int twice(int n) => n * 2;\nfinal values = [1, 2, 3, 4, 5];\nfinal result = values.where((n) => n.isEven)\n    .map(twice).fold(0, (a, b) => a + b);',
    () async {
      int twice(int n) => n * 2;
      final values = [1, 2, 3, 4, 5];
      final result = values
          .where((n) => n.isEven)
          .map(twice)
          .fold(0, (a, b) => a + b);
      return 'Исходные: $values\nЧётные: [2, 4]\nПосле twice: [4, 8]\nСумма: $result';
    },
  ),
  Lesson(
    '1.4',
    'Объектно-ориентированное программирование',
    'StudyItem — абстрактный класс. StudyTask наследует его и переопределяет summary. Поля задачи неизменяемые; copyWith создаёт новую версию. TaskRepository задаёт контракт хранения, LocalTaskRepository реализует его.',
    'abstract class StudyItem {\n  String get summary;\n}\n// Полиморфизм:\nStudyItem item = StudyTask(\n  id: "demo", title: "ООП", subject: "Dart");\nprint(item.summary);',
    () async {
      StudyItem item = StudyTask(id: 'demo', title: 'ООП', subject: 'Dart');
      return 'Тип переменной: StudyItem\nТип объекта: ${item.runtimeType}\nПереопределённый getter: ${item.summary}';
    },
  ),
  Lesson(
    '1.5',
    'Структуры данных',
    'List хранит задачи по порядку, Set — уникальные предметы, Map — число задач по предмету. Модель преобразуется в Map для сохранения JSON.',
    'final subjects = ["Dart", "Flutter", "Dart"];\nfinal unique = subjects.toSet();\nfinal counts = <String, int>{};\nfor (final subject in subjects) {\n  counts[subject] = (counts[subject] ?? 0) + 1;\n}',
    () async {
      final subjects = ['Dart', 'Flutter', 'Dart'];
      final counts = <String, int>{};
      for (final subject in subjects) {
        counts[subject] = (counts[subject] ?? 0) + 1;
      }
      return 'List: $subjects\nSet: ${subjects.toSet()}\nMap: $counts';
    },
  ),
  Lesson(
    '1.6',
    'Асинхронное программирование',
    'Future представляет будущий результат. async/await позволяют дождаться его, не блокируя UI. Stream отдаёт последовательность событий. Здесь задержки учебные; загрузка задач и Firebase выполняют реальные асинхронные операции.',
    'Future<String> load() async {\n  await Future<void>.delayed(\n    const Duration(milliseconds: 500));\n  return "Загружено";\n}\nawait for (final event in Stream.fromIterable([1, 2, 3])) {\n  print(event);\n}',
    () async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final events = <int>[];
      await for (final value in Stream<int>.fromIterable([1, 2, 3])) {
        events.add(value);
      }
      return 'Future завершён: загружено\nСобытия Stream: $events\nUI оставался отзывчивым.';
    },
  ),
  Lesson(
    '1.7',
    'Первое приложение Flutter',
    'MaterialApp задаёт тему, Scaffold — каркас экрана, NavigationBar — навигацию. StatefulWidget хранит изменяемое состояние. setState обновляет интерфейс. Попробуйте создать и отметить задачу на вкладке «План».',
    'setState(() {\n  selectedIndex = 1;\n});\n// Перестроение дерева виджетов\n// отражает новое состояние.',
    () async =>
        'В приложении: Material 3, навигация, формы, диалоги, карточки, прогресс и адаптивная ширина.\nПрактика: создайте задачу на вкладке «План».',
  ),
  Lesson(
    '1.8',
    'Форма регистрации',
    'Form и TextFormField проверяют имя, email, пароль и повтор пароля. Пароль скрыт, но его можно показать. Во время отправки повторное нажатие блокируется. Откройте регистрацию с экрана входа.',
    'if (formKey.currentState!.validate()) {\n  await auth.register(name, email, password);\n}',
    () async =>
        'Проверки: имя от 2 символов; email с доменом; пароль от 8 символов; совпадение повторного пароля.\nРегистрация доступна на экране входа; требуется Firebase.',
  ),
  Lesson(
    '1.9',
    'Авторизация + Firebase',
    'Firebase Authentication выполняет регистрацию, вход, восстановление пароля и выход. Stream сервиса AuthService управляет сессией до закрытия приложения. Гостевой режим отдельный: он не создаёт Firebase-пользователя. Задачи сохраняются локально отдельно для каждого uid.',
    'await auth.signIn(email, password);\nauth.changes; // Stream<AppUser?>\n// AuthService вызывает Firebase REST API.',
    () async =>
        'Поддерживаются Email/Password, сброс пароля, сессия в памяти и выход.\nДля реального входа подключите свой Firebase по README.md.',
  ),
];
