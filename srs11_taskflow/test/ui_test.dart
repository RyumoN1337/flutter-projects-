import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:taskflow/main.dart';
import 'package:taskflow/core/di/dependencies.dart';
import 'package:taskflow/core/errors/failure.dart';
import 'package:taskflow/core/errors/result.dart';
import 'package:taskflow/src/data/datasources/local/database/app_database.dart'
    show AppDatabase;
import 'package:taskflow/src/presentation/bloc/app_cubit.dart';
import 'package:taskflow/src/presentation/bloc/resource_cubit.dart';
import 'package:taskflow/src/presentation/widgets/resource_view.dart';

import 'support/test_facade.dart';

Future<void> settleData(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pump();
}

void main() {
  for (final width in [390.0, 1200.0]) {
    testWidgets('Five original screens fit $width and preserve interactions', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      final db = AppDatabase(NativeDatabase.memory());
      late GetIt di;
      late int user, project, task;
      await tester.runAsync(() async {
        di = await configureDependencies(
          container: GetIt.asNewInstance(),
          database: db,
          client: MockClient((_) async => http.Response('[]', 200)),
        );
        final f = TestFacade(db);
        user = await f.saveUser('Анна', 'a@example.com');
        project = await f.saveProject('Учебный проект', 'Описание', 'active');
        await f.addMember(project, user, 'Owner');
        task = await f.saveTask(
          title: 'Проверка интерфейса',
          description: 'Задача для проверки',
          project: project,
          assignee: user,
          priority: 'medium',
          status: 'todo',
          deadline: DateTime(2030),
          actor: user,
        );
      });
      final cubit = di<AppCubit>();
      cubit.actor = user;
      await tester.pumpWidget(TaskFlowApp(state: cubit));
      for (var i = 0; i < 5; i++) {
        cubit.update(() => cubit.section = i);
        await settleData(tester);
        expect(tester.takeException(), isNull, reason: 'section $i at $width');
      }
      cubit.showTasks();
      await settleData(tester);
      expect(find.text('Проверка интерфейса'), findsOneWidget);
      await tester.tap(find.text('Проверка интерфейса'));
      await settleData(tester);
      await tester.pumpAndSettle();
      expect(find.text('В избранное'), findsOneWidget);
      await tester.tap(find.text('В избранное'));
      await settleData(tester);
      await tester.pumpAndSettle();
      expect(find.text('Убрать из избранного'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        expect((await TestFacade(db).task(task)).isFavorite, isTrue);
      });
      await tester.tap(find.byTooltip('Закрыть'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Только избранные'));
      await settleData(tester);
      expect(find.text('★ Проверка интерфейса'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      final closing = cubit.close();
      for (var tick = 0; tick < 30; tick++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await closing;
      await di.reset();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }
  testWidgets(
    'Resource widget renders Loading, Error, Retry, Success and Empty',
    (tester) async {
      var attempt = 0;
      final source = StreamController<Result<List<User>>>();
      final cubit = ResourceCubit<User>(() {
        attempt++;
        return attempt == 1
            ? source.stream
            : Stream.value(const Success([User(name: 'Анна')]));
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RowsView<User>(
              resource: cubit,
              builder: (items) =>
                  Text(items.isEmpty ? 'Пустой список' : items.first.name),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      source.add(const Failed(NetworkFailure()));
      await tester.pump();
      expect(find.text(const NetworkFailure().message), findsOneWidget);
      await tester.tap(find.text('Повторить'));
      await settleData(tester);
      await tester.pumpAndSettle();
      expect(attempt, 2);
      expect(find.text('Анна'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await finishAsync(tester, cubit.close());
      await finishAsync(tester, source.close());
      final empty = ResourceCubit<User>(() => Stream.value(const Success([])));
      await tester.pumpWidget(
        MaterialApp(
          home: RowsView<User>(
            resource: empty,
            builder: (items) => const Text('Пустой список'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Пустой список'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await finishAsync(tester, empty.close());
    },
  );
}

Future<void> finishAsync(WidgetTester tester, Future<void> future) async {
  bool done = false;
  Object? error;
  future.then(
    (_) {
      done = true;
    },
    onError: (Object e) {
      error = e;
      done = true;
    },
  );
  for (var i = 0; i < 100 && !done; i++) {
    await tester.pump(const Duration(milliseconds: 10));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
  expect(done, isTrue, reason: 'Asynchronous cleanup must finish');
  if (error != null) throw error!;
}
