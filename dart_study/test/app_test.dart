import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dart_study/main.dart';
import 'package:dart_study/data/lessons.dart';
import 'package:dart_study/models/study_task.dart';
import 'package:dart_study/services/task_repository.dart';
import 'package:dart_study/services/auth_service.dart';

void main() {
  test('Задачи сохраняются и изолированы по пользователям', () async {
    SharedPreferences.setMockInitialValues({});
    final first = LocalTaskRepository('a');
    await first.save([
      StudyTask(id: 'custom', title: 'Тест', subject: 'Dart', done: true),
    ]);
    expect((await first.load()).single.done, true);
    expect(
      (await LocalTaskRepository('b').load()).any((t) => t.id == 'custom'),
      false,
    );
    await first.save([]);
    expect(await first.load(), isEmpty);
  });
  test('Вычисления примеров Dart', () async {
    expect(lessons.length, 9);
    expect(await lessons[1].run(), contains('83.33'));
    expect(await lessons[2].run(), contains('Сумма: 12'));
    expect(await lessons[4].run(), contains('Dart: 2'));
    expect(await lessons[5].run(), contains('[1, 2, 3]'));
  });
  test('Firebase sign-in отправляет запрос и выдаёт пользователя', () async {
    final auth = AuthService(
      key: 'test-key',
      client: MockClient((request) async {
        expect(request.url.path, '/v1/accounts:signInWithPassword');
        expect(jsonDecode(request.body)['email'], 'a@example.com');
        return http.Response(
          jsonEncode({
            'localId': 'uid1',
            'email': 'a@example.com',
            'displayName': 'Артём',
          }),
          200,
        );
      }),
    );
    await auth.signIn(' a@example.com ', 'password');
    expect((await auth.changes.first)?.uid, 'uid1');
    await auth.signOut();
    expect(await auth.changes.first, isNull);
    auth.dispose();
  });
  test('Неверный пароль не создаёт сессию', () async {
    final auth = AuthService(
      key: 'test',
      client: MockClient(
        (_) async => http.Response(
          '{"error":{"message":"INVALID_LOGIN_CREDENTIALS"}}',
          400,
        ),
      ),
    );
    await expectLater(
      auth.signIn('a@example.com', 'bad'),
      throwsA(isA<AuthFailure>()),
    );
    expect(await auth.changes.first, isNull);
    auth.dispose();
  });
  testWidgets('Гостевой вход, создание задачи и её выполнение', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const StudyApp());
    await tester.tap(find.text('Посмотреть как гость'));
    await tester.pumpAndSettle();
    expect(find.text('Твой учебный план'), findsOneWidget);
    await tester.tap(find.text('Новая задача'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Защитить проект');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      (await LocalTaskRepository(
        'guest',
      ).load()).any((t) => t.title == 'Защитить проект'),
      true,
    );
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(
      (await LocalTaskRepository('guest').load()).where((t) => t.done).length,
      2,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('Регистрация проверяет пустые поля', (tester) async {
    await tester.pumpWidget(const StudyApp());
    await tester.tap(find.text('Нет аккаунта? Регистрация'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Зарегистрироваться'));
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(find.text('Введите корректный email'), findsOneWidget);
    expect(find.text('Минимум 8 символов'), findsOneWidget);
  });
}
