import 'package:flutter/material.dart';
import '../data/lessons.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Лаборатория Dart',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text(
        '9 тем • от первой переменной до Firebase\nОткройте тему и запустите пример.',
      ),
      const SizedBox(height: 20),
      for (final lesson in lessons)
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: CircleAvatar(child: Text(lesson.number)),
            title: Text(lesson.title),
            subtitle: const Text('Объяснение · код · результат'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LessonScreen(lesson: lesson),
              ),
            ),
          ),
        ),
    ],
  );
}

class LessonScreen extends StatefulWidget {
  final Lesson lesson;
  const LessonScreen({super.key, required this.lesson});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool busy = false;
  String? output;
  Future<void> run() async {
    setState(() {
      busy = true;
      output = null;
    });
    try {
      final result = await widget.lesson.run();
      if (mounted) setState(() => output = result);
    } catch (e) {
      if (mounted) setState(() => output = 'Ошибка выполнения: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Тема ${widget.lesson.number}')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              widget.lesson.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              widget.lesson.explanation,
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF20263E),
                borderRadius: BorderRadius.circular(18),
              ),
              child: SelectableText(
                widget.lesson.code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: Color(0xFFE0E6FF),
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: busy ? null : run,
              icon: const Icon(Icons.play_arrow),
              label: Text(busy ? 'Выполняется…' : 'Запустить пример'),
            ),
            if (busy)
              const Padding(
                padding: EdgeInsets.all(20),
                child: LinearProgressIndicator(),
              ),
            if (output != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Результат',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      SelectableText(output!),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
