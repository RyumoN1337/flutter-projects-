import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:taskflow/core/di/dependencies.dart';
import 'package:taskflow/core/errors/failure.dart';
import 'package:taskflow/core/errors/result.dart';
import 'package:taskflow/core/rest_client/rest_client.dart';
import 'package:taskflow/models/record_dto.dart';
import 'package:taskflow/src/data/datasources/local/database/app_database.dart'
    show AppDatabase;
import 'package:taskflow/src/data/datasources/local/taskflow_local_datasource.dart';
import 'package:taskflow/src/data/datasources/remote/task_template_remote_datasource.dart';
import 'package:taskflow/src/data/mapper/entity_mapper.dart';
import 'package:taskflow/src/data/repositories/taskflow_repository_impl.dart';
import 'package:taskflow/src/domain/repositories/taskflow_repository.dart';
import 'package:taskflow/src/domain/usecases/usecases.dart';
import 'package:taskflow/src/domain/usecases/task_rules.dart';
import 'package:taskflow/src/presentation/bloc/app_cubit.dart';
import 'package:taskflow/src/presentation/bloc/resource_cubit.dart';

import 'support/test_facade.dart';

// Only the methods used by SaveUser are implemented. No Flutter/SQLite is
// involved in its business decisions; this verifies dependency inversion.
class MemoryUserRepository implements TaskFlowRepository {
  User? saved;
  bool duplicate = false;
  @override
  Future<T> transaction<T>(Future<T> Function() action) => action();
  @override
  Future<bool> emailExists(String email, int exceptId) async => duplicate;
  @override
  Future<int> storeUser(User value) async {
    saved = value;
    return 7;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('Domain has no framework, storage or Presentation dependencies', () {
    for (final file
        in Directory('lib/src/domain')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final imports = RegExp(r"(?:import|export)\s+'([^']+)'")
          .allMatches(file.readAsStringSync())
          .map((m) => m[1]!);
      for (final path in imports) {
        expect(
          path,
          isNot(
            matches(
              r'flutter|drift|http|dio|firebase|dart:io|/data/|presentation|/models/',
            ),
          ),
          reason: file.path,
        );
      }
    }
  });
  test(
    'Presentation cannot import concrete repositories, data sources or DTOs',
    () {
      for (final file
          in Directory('lib/src/presentation')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart'))) {
        final text = file.readAsStringSync();
        expect(
          text,
          isNot(contains('TaskFlowRepositoryImpl')),
          reason: file.path,
        );
        expect(text, isNot(contains('customSelect')), reason: file.path);
        for (final match in RegExp(r"import\s+'([^']+)'").allMatches(text)) {
          expect(
            match[1],
            isNot(matches(r'/data/|/models/|drift|package:http|rest_client')),
            reason: file.path,
          );
        }
      }
    },
  );
  test(
    'SaveUser business logic works against an abstract in-memory repository',
    () async {
      final r = MemoryUserRepository();
      final action = SaveUser(r, TaskRules(r, clock: () => DateTime(2030)));
      expect((await action(' Анна ', ' ANNA@EXAMPLE.COM ')).getOrThrow(), 7);
      expect(r.saved!.name, 'Анна');
      expect(r.saved!.email, 'anna@example.com');
      r.duplicate = true;
      expect(await action('Анна', 'anna@example.com'), isA<Failed<int>>());
    },
  );
  test('Data mapper returns an immutable entity instead of a DTO', () {
    final fields = <String, Object?>{
      'id': 9,
      'name': 'Анна',
      'email': 'a@b.test',
      'registered_at': 123,
    };
    final dto = RecordDto(fields);
    final entity = EntityMapper.user(dto);
    fields['name'] = 'Changed';
    expect(entity, isA<User>());
    expect(entity.name, 'Анна');
    expect(entity.id, 9);
  });
  for (final status in [400, 401, 500]) {
    test('HTTP $status is mapped to a safe typed Failure', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final client = MockClient(
        (_) async => http.Response('SECRET database stack trace', status),
      );
      final repo = TaskFlowRepositoryImpl(
        TaskFlowLocalDataSource(db),
        TaskTemplateRemoteDataSource(RestClient(client)),
      );
      final result = await LoadTemplates(repo, TaskRules(repo))();
      expect(result, isA<Failed<List<TaskTemplate>>>());
      final f = (result as Failed<List<TaskTemplate>>).failure;
      expect(f, switch (status) {
        400 => isA<ValidationFailure>(),
        401 => isA<UnauthorizedFailure>(),
        _ => isA<ServerFailure>(),
      });
      expect(f.message, isNot(contains('SECRET')));
      await db.close();
      client.close();
    });
  }
  for (final type in [
    'offline',
    'timeout',
    'invalidJson',
    'invalidDto',
    'unknown',
  ]) {
    test('Remote $type is handled centrally', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final client = MockClient((_) async {
        if (type == 'offline') throw const SocketException('secret host');
        if (type == 'timeout') throw TimeoutException('private url');
        if (type == 'unknown') throw StateError('private token');
        return http.Response(
          type == 'invalidJson' ? 'not-json' : '[{"id":"broken","title":10}]',
          200,
        );
      });
      final repo = TaskFlowRepositoryImpl(
        TaskFlowLocalDataSource(db),
        TaskTemplateRemoteDataSource(RestClient(client)),
      );
      final result = await LoadTemplates(repo, TaskRules(repo))();
      final f = (result as Failed<List<TaskTemplate>>).failure;
      expect(
        f,
        type == 'offline' || type == 'timeout'
            ? isA<NetworkFailure>()
            : isA<UnknownFailure>(),
      );
      expect(f.message, isNot(matches('secret|private|broken')));
      await db.close();
      client.close();
    });
  }
  test('Remote DTO becomes a TaskTemplate entity', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final client = MockClient(
      (_) async =>
          http.Response('[{"id":2,"title":"Template","completed":false}]', 200),
    );
    final repo = TaskFlowRepositoryImpl(
      TaskFlowLocalDataSource(db),
      TaskTemplateRemoteDataSource(RestClient(client)),
    );
    final items = (await LoadTemplates(repo, TaskRules(repo))()).getOrThrow();
    expect(items.single, isA<TaskTemplate>());
    expect(items.single.title, 'Template');
    await db.close();
    client.close();
  });
  test(
    'Cubit emits Loading then Empty and does not duplicate subscription',
    () async {
      var calls = 0;
      final cubit = ResourceCubit<User>(() {
        calls++;
        return Stream.value(const Success(<User>[]));
      });
      expect(cubit.state, isA<Loading<User>>());
      await cubit.load();
      await cubit.load();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<Empty<User>>());
      expect(calls, 1);
      await cubit.close();
    },
  );
  test('Cubit retries Error to Loaded and only exposes safe Failure', () async {
    var calls = 0;
    final cubit = ResourceCubit<User>(() {
      calls++;
      return Stream.value(
        calls == 1
            ? const Failed(NetworkFailure())
            : const Success([User(id: 1, name: 'Анна')]),
      );
    });
    await cubit.load();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isA<ResourceError<User>>());
    await cubit.refresh();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isA<Loaded<User>>());
    expect(calls, 2);
    await cubit.close();
  });
  test('Cubit hides unexpected technical stream errors', () async {
    final c = ResourceCubit<User>(
      () => Stream.error(StateError('password=secret')),
    );
    await c.load();
    await Future<void>.delayed(Duration.zero);
    expect((c.state as ResourceError<User>).failure, isA<UnknownFailure>());
    await c.close();
  });
  test('Cubit cancels its subscription on close', () async {
    var cancelled = false;
    final source = StreamController<Result<List<User>>>(
      onCancel: () => cancelled = true,
    );
    final c = ResourceCubit<User>(() => source.stream);
    await c.load();
    await c.close();
    expect(cancelled, isTrue);
    await source.close();
  });
  test(
    'DI central graph, shared repository and independent Cubit factories',
    () async {
      final di = await configureDependencies(
        container: GetIt.asNewInstance(),
        database: AppDatabase(NativeDatabase.memory()),
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      expect(
        identical(di<UsersRepository>(), di<TaskFlowRepository>()),
        isTrue,
      );
      final a = di<AppCubit>();
      final b = di<AppCubit>();
      expect(identical(a, b), isFalse);
      expect(identical(a.users(), a.users()), isTrue);
      expect(
        identical(a.tasks(const TaskFilter()), a.tasks(const TaskFilter())),
        isTrue,
      );
      await a.close();
      await b.close();
      await di.reset();
    },
  );
  test('Search debounce applies only the last input', () async {
    final di = await configureDependencies(
      container: GetIt.asNewInstance(),
      database: AppDatabase(NativeDatabase.memory()),
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    final c = di<AppCubit>();
    var emissions = 0;
    final sub = c.stream.listen((_) => emissions++);
    c.setSearch('a');
    c.setSearch('ab');
    c.setSearch('abc');
    expect(c.search, '');
    await Future<void>.delayed(const Duration(milliseconds: 410));
    expect(c.search, 'abc');
    expect(emissions, 1);
    await sub.cancel();
    await c.close();
    await di.reset();
  });
  test('Favorite survives restart and supports SQL filtering', () async {
    final dir = await Directory.systemTemp.createTemp('srs11_favorite');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    try {
      var f = TestFacade(db);
      final u = await f.saveUser('Анна', 'anna@example.com');
      final p = await f.saveProject('Проект', '', 'active');
      await f.addMember(p, u, 'Owner');
      final id = await f.saveTask(
        title: 'Избранная',
        description: '',
        project: p,
        assignee: u,
        priority: 'medium',
        status: 'todo',
        deadline: DateTime(2030),
        actor: u,
      );
      await f.toggleFavorite(id);
      expect((await f.task(id)).isFavorite, isTrue);
      await db.close();
      db = AppDatabase(NativeDatabase(file));
      f = TestFacade(db);
      expect(
        (await f.tasks(const TaskFilter(favoritesOnly: true)).first).single.id,
        id,
      );
      await f.toggleFavorite(id);
      expect(
        await f.tasks(const TaskFilter(favoritesOnly: true)).first,
        isEmpty,
      );
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
  test(
    'Real SRS10 v2 database migrates to v3 without losing history',
    () async {
      final dir = await Directory.systemTemp.createTemp('srs11_migration');
      final file = File('${dir.path}/db.sqlite');
      final old = sqlite.sqlite3.open(file.path);
      old.execute(File('test/fixtures/schema_v2.sql').readAsStringSync());
      old.execute(
        "INSERT INTO users VALUES(1,'Анна','a@example.com',1);INSERT INTO projects VALUES(1,'Проект','',1,NULL,'active');INSERT INTO project_members VALUES(1,1,'Owner');INSERT INTO tasks(id,title,project_id,assignee_id,priority,status,deadline,created_at,updated_at) VALUES(1,'Старая задача',1,1,'critical','todo',1,1,1);INSERT INTO task_history(task_id,new_status,actor_id,actor_name,kind,created_at) VALUES(1,'todo',1,'Анна','created',1);PRAGMA user_version=2;",
      );
      old.close();
      final db = AppDatabase(NativeDatabase(file));
      try {
        final f = TestFacade(db);
        final t = await f.task(1);
        expect(t.title, 'Старая задача');
        expect(t.priority, 'critical');
        expect(t.isFavorite, isFalse);
        expect(await f.history(1).first, hasLength(1));
        expect(
          (await f.query('PRAGMA user_version')).single['user_version'],
          3,
        );
        expect(await f.query('PRAGMA foreign_key_check'), isEmpty);
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
}
