// ignore_for_file: avoid_print
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:dart_study/data/lessons.dart';
import 'package:dart_study/models/study_task.dart';
import 'package:dart_study/services/auth_service.dart';

void check(bool condition, String name) {
  if (!condition) throw StateError('FAIL: $name');
  print('PASS: $name');
}

Future<void> main() async {
  final task = StudyTask(id: '1', title: 'Test', subject: 'Dart');
  check(StudyTask.fromJson(task.copyWith(done: true).toJson()).done && !task.done, 'model roundtrip and immutability');
  check((await lessons[1].run()).contains('83.33'), 'variables and loop');
  check((await lessons[2].run()).contains('12'), 'functional calculation');
  check((await lessons[4].run()).contains('Dart: 2'), 'collections');
  check((await lessons[5].run()).contains('[1, 2, 3]'), 'async stream');
  final calls = <String>[];
  final auth = AuthService(key: 'test', client: MockClient((request) async {
    calls.add(request.url.path);
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    if (body['password'] == 'bad') {
      return http.Response('{"error":{"message":"INVALID_LOGIN_CREDENTIALS"}}', 400);
    }
    return http.Response('{"localId":"uid1","email":"a@example.com","idToken":"test-token"}', 200);
  }));
  try {
    await auth.signIn('a@example.com', 'bad');
    throw StateError('Invalid password was accepted');
  } on AuthFailure {
    check(await auth.changes.first == null, 'failed login has no session');
  }
  await auth.register('Artem', 'a@example.com', 'password');
  check((await auth.changes.first)?.displayName == 'Artem' && calls.contains('/v1/accounts:update'), 'registration and profile update');
  await auth.reset('a@example.com');
  check(calls.last == '/v1/accounts:sendOobCode', 'password reset endpoint');
  await auth.signOut();
  check(await auth.changes.first == null, 'sign out');
  await auth.signIn('a@example.com', 'password');
  check((await auth.changes.first)?.uid == 'uid1', 'sign in');
  auth.dispose();
}
