import 'package:flutter/material.dart';

import '../bloc/app_cubit.dart';
import 'resource_view.dart';
import 'forms.dart';

Future<void> showTemplates(BuildContext context, AppCubit cubit) async {
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Шаблоны задач'),
      content: SizedBox(
        width: 520,
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Примеры из JSONPlaceholder. Загружаются по запросу; ваши проекты и задачи не отправляются в сеть.',
            ),
            const SizedBox(height: 12),
            Expanded(
              child: RowsView<TaskTemplate>(
                resource: cubit.templates(),
                builder: (items) => items.isEmpty
                    ? const Center(child: Text('Шаблонов пока нет.'))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (itemContext, index) {
                          final template = items[index];
                          return ListTile(
                            title: Text(template.title),
                            trailing: const Icon(Icons.add),
                            onTap: () async {
                              Navigator.pop(c);
                              await editRecord(
                                context,
                                cubit,
                                'task',
                                actor: cubit.actor,
                                project: cubit.project,
                                presetTitle: template.title,
                              );
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: cubit.templates().refresh,
          child: const Text('Обновить'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Закрыть'),
        ),
      ],
    ),
  );
}
