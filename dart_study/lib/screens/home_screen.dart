import 'package:flutter/material.dart';
import '../models/study_task.dart';
import '../services/task_repository.dart';
import 'lessons_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userId, displayName;
  final bool guest;
  final Future<void> Function() onSignOut;
  const HomeScreen({
    super.key,
    required this.userId,
    required this.displayName,
    required this.guest,
    required this.onSignOut,
  });
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TaskRepository repository = LocalTaskRepository(widget.userId);
  List<StudyTask> tasks = [];
  int tab = 0, filter = 0;
  String query = '';
  bool loading = true, saving = false;
  String? loadError;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      final loaded = await repository.load();
      if (mounted) setState(() => tasks = loaded);
    } catch (_) {
      if (mounted) {
        setState(() => loadError = 'Не удалось прочитать сохранённые задачи.');
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> save(List<StudyTask> next) async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await repository.save(next);
      if (mounted) setState(() => tasks = next);
    } catch (_) {
      if (mounted) message('Сохранение не удалось. Изменения не применены.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> edit([StudyTask? task]) async {
    final result = await showDialog<StudyTask>(
      context: context,
      builder: (_) => TaskDialog(task: task),
    );
    if (result == null || !mounted) return;
    await save(
      task == null
          ? [...tasks, result]
          : tasks.map((e) => e.id == result.id ? result : e).toList(),
    );
  }

  Future<void> remove(StudyTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить задачу?'),
        content: Text(task.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await save(tasks.where((e) => e.id != task.id).toList());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Dart Study'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Chip(
            avatar: Icon(
              widget.guest
                  ? Icons.explore_outlined
                  : Icons.verified_user_outlined,
              size: 18,
            ),
            label: Text(widget.guest ? 'Гостевой режим' : 'Firebase'),
          ),
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: switch (tab) {
          0 => plan(),
          1 => const LessonsScreen(),
          _ => profile(),
        },
      ),
    ),
    floatingActionButton: tab == 0 && !loading && loadError == null
        ? FloatingActionButton.extended(
            onPressed: saving ? null : () => edit(),
            icon: const Icon(Icons.add),
            label: const Text('Новая задача'),
          )
        : null,
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'План',
        ),
        NavigationDestination(icon: Icon(Icons.code), label: 'Dart'),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Профиль',
        ),
      ],
    ),
  );

  Widget plan() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(loadError!),
            TextButton(onPressed: load, child: const Text('Повторить')),
          ],
        ),
      );
    }
    // 1.3: чистые преобразования коллекций, лямбда-функции, fold.
    final done = tasks.where((t) => t.done).length;
    final subjects = tasks.map((t) => t.subject).toSet();
    final visible =
        tasks
            .where(
              (t) =>
                  (filter == 0 || (filter == 1 ? !t.done : t.done)) &&
                  '${t.title} ${t.subject}'.toLowerCase().contains(
                    query.toLowerCase(),
                  ),
            )
            .toList()
          ..sort((a, b) => b.priority.index.compareTo(a.priority.index));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        Text(
          'Твой учебный план',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text('Небольшие шаги. Большой прогресс.'),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4355B9), Color(0xFF7976D8)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ПРОГРЕСС ОБУЧЕНИЯ',
                style: TextStyle(color: Colors.white70, letterSpacing: 1.5),
              ),
              const SizedBox(height: 12),
              Text(
                '$done из ${tasks.length} задач',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: tasks.isEmpty ? 0 : done / tasks.length,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFFB8F1DE),
                backgroundColor: Colors.white24,
              ),
              const SizedBox(height: 12),
              Text(
                '${subjects.length} предмета • ${tasks.length - done} в работе',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(
            hintText: 'Найти задачу или предмет',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (int i = 0; i < 3; i++)
              ChoiceChip(
                label: Text(['Все', 'В работе', 'Готово'][i]),
                selected: filter == i,
                onSelected: (_) => setState(() => filter = i),
              ),
          ],
        ),
        if (saving) const LinearProgressIndicator(),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Задач пока нет. Добавьте новую или измените поиск.'),
          ),
        for (final task in visible)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Checkbox(
                    value: task.done,
                    onChanged: saving
                        ? null
                        : (v) => save(
                            tasks
                                .map(
                                  (e) =>
                                      e.id == task.id ? e.copyWith(done: v) : e,
                                )
                                .toList(),
                          ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: saving ? null : () => edit(task),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                decoration: task.done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${task.subject} • ${priorityLabel(task.priority)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    enabled: !saving,
                    tooltip: 'Действия с задачей',
                    onSelected: (v) => v == 'edit' ? edit(task) : remove(task),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Изменить')),
                      PopupMenuItem(value: 'delete', child: Text('Удалить')),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget profile() => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 48)),
      const SizedBox(height: 16),
      Text(
        widget.displayName,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 24),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            widget.guest
                ? 'Вы вошли как гость. Firebase-аккаунт не создан. Задачи гостя сохраняются на этом устройстве.'
                : 'Вход выполнен через Firebase Authentication. Задачи сохраняются на этом устройстве отдельно для вашего аккаунта. Облачной синхронизации задач нет.',
          ),
        ),
      ),
      const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'О проекте\n\nFlutter + Dart • Material 3\n9 тем курса • Планировщик задач\nРегистрация и авторизация Firebase\n\nОткройте вкладку Dart, чтобы изучить код и выполнить примеры.',
          ),
        ),
      ),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: saving
            ? null
            : () async {
                try {
                  await widget.onSignOut();
                } catch (_) {
                  if (mounted) message('Не удалось выйти. Повторите попытку.');
                }
              },
        icon: const Icon(Icons.logout),
        label: const Text('Выйти'),
      ),
    ],
  );
}

String priorityLabel(Priority priority) => switch (priority) {
  Priority.low => 'Низкий приоритет',
  Priority.normal => 'Обычный приоритет',
  Priority.high => 'Высокий приоритет',
};

class TaskDialog extends StatefulWidget {
  final StudyTask? task;
  const TaskDialog({super.key, this.task});
  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.task?.title);
  late final subject = TextEditingController(
    text: widget.task?.subject ?? 'Dart',
  );
  late Priority priority = widget.task?.priority ?? Priority.normal;
  @override
  void dispose() {
    title.dispose();
    subject.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.task == null ? 'Новая задача' : 'Изменить задачу'),
    content: SingleChildScrollView(
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: title,
              autofocus: true,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Название'),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Введите название' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: subject,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'Предмет'),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Введите предмет' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Priority>(
              initialValue: priority,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Приоритет'),
              items: Priority.values
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text(priorityLabel(p)),
                    ),
                  )
                  .toList(),
              onChanged: (p) {
                if (p != null) setState(() => priority = p);
              },
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Отмена'),
      ),
      FilledButton(
        onPressed: () {
          if (!form.currentState!.validate()) return;
          Navigator.pop(
            context,
            StudyTask(
              id:
                  widget.task?.id ??
                  DateTime.now().microsecondsSinceEpoch.toString(),
              title: title.text.trim(),
              subject: subject.text.trim(),
              priority: priority,
              done: widget.task?.done ?? false,
            ),
          );
        },
        child: const Text('Сохранить'),
      ),
    ],
  );
}
