import 'dart:io';
import 'dart:async';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../models/record_dto.dart';
import '../data_exception.dart';
import 'database/app_database.dart';

/// SQLite and filesystem mechanics only. Business decisions belong to Domain.
class TaskFlowLocalDataSource {
  final AppDatabase db;
  final Future<Directory> Function() storageDirectory;
  TaskFlowLocalDataSource(
    this.db, {
    Future<Directory> Function()? storageDirectory,
  }) : storageDirectory = storageDirectory ?? getApplicationSupportDirectory;
  List<Variable> vars(List<Object?> args) => args
      .map(
        (a) => a == null
            ? const Variable<String>(null)
            : a is int
            ? Variable<int>(a)
            : a is bool
            ? Variable<int>(a ? 1 : 0)
            : Variable<String>(a as String),
      )
      .toList();
  Future<T> _safe<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DataException {
      rethrow;
    } catch (_) {
      throw const LocalStorageException();
    }
  }

  Future<List<RecordDto>> query(String sql, [List<Object?> args = const []]) =>
      _safe(
        () async => (await db.customSelect(sql, variables: vars(args)).get())
            .map((r) => RecordDto(r.data))
            .toList(),
      );
  Stream<List<RecordDto>> watch(String sql, [List<Object?> args = const []]) {
    try {
      final tables = db.allTables
          .where((t) => RegExp('\\b${t.actualTableName}\\b').hasMatch(sql))
          .toSet();
      return db
          .customSelect(sql, variables: vars(args), readsFrom: tables)
          .watch()
          .map((r) => r.map((e) => RecordDto(e.data)).toList())
          .transform(
            StreamTransformer<List<RecordDto>, List<RecordDto>>.fromHandlers(
              handleError:
                  (
                    Object e,
                    StackTrace stack,
                    EventSink<List<RecordDto>> sink,
                  ) {
                    sink.addError(const LocalStorageException(), stack);
                  },
            ),
          );
    } catch (_) {
      return Stream.error(const LocalStorageException());
    }
  }

  Future<int> write(String sql, [List<Object?> args = const []]) => _safe(
    () => db.customInsert(
      sql,
      variables: vars(args),
      updates: db.allTables.toSet(),
    ),
  );
  Future<int> store(String table, RecordDto dto) async {
    final data = Map<String, Object?>.from(dto.fields);
    final id = (data.remove('id') as int?) ?? 0;
    if (id == 0) {
      return write(
        'INSERT INTO $table(${data.keys.join(',')}) VALUES(${List.filled(data.length, '?').join(',')})',
        data.values.toList(),
      );
    }
    await write(
      'UPDATE $table SET ${data.keys.map((k) => '$k=?').join(',')} WHERE id=?',
      [...data.values, id],
    );
    return id;
  }

  Future<void> attach(int task, String source, int timestamp) => _safe(
    () async {
      final dir = Directory(
        p.join((await storageDirectory()).path, 'attachments', '$task'),
      );
      await dir.create(recursive: true);
      final filename = p.basename(source);
      final copy = File(
        p.join(dir.path, '${DateTime.now().microsecondsSinceEpoch}_$filename'),
      );
      await File(source).copy(copy.path);
      try {
        await write(
          'INSERT INTO attachments(task_id,name,local_path,created_at) VALUES(?,?,?,?)',
          [task, filename, copy.path, timestamp],
        );
      } catch (_) {
        await copy.delete();
        rethrow;
      }
    },
  );
  Future<void> removeAttachment(int id) => _safe(() async {
    final records = await query(
      'SELECT local_path FROM attachments WHERE id=?',
      [id],
    );
    await write('DELETE FROM attachments WHERE id=?', [id]);
    if (records.isNotEmpty) {
      final file = File(records.first.fields['local_path'] as String);
      if (await file.exists()) await file.delete();
    }
  });
}
