import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AppUser {
  final String uid;
  final String? email, displayName;
  const AppUser(this.uid, this.email, this.displayName);
}

class AuthFailure implements Exception {
  final String code;
  const AuthFailure(this.code);
}

// Официальный Firebase Authentication REST API. Пароли и токены на диск не пишутся.
// Сессия действует до выхода/закрытия приложения; затем нужен новый вход.
class AuthService {
  static const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const configured = apiKey != '';
  final http.Client _client;
  final String _key;
  final _events = StreamController<AppUser?>.broadcast();
  AppUser? _user;
  AuthService({http.Client? client, String? key})
    : _client = client ?? http.Client(),
      _key = key ?? apiKey;
  Stream<AppUser?> get changes async* {
    yield _user;
    yield* _events.stream;
  }

  Future<Map<String, dynamic>> _post(
    String method,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.https(
              'identitytoolkit.googleapis.com',
              '/v1/accounts:$method',
              {'key': _key},
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        throw AuthFailure(
          (data['error']?['message'] as String? ?? 'UNKNOWN')
              .split(' : ')
              .first,
        );
      }
      return data;
    } on TimeoutException {
      throw const AuthFailure('NETWORK');
    } on http.ClientException {
      throw const AuthFailure('NETWORK');
    }
  }

  Future<void> signIn(String email, String password) async {
    final data = await _post('signInWithPassword', {
      'email': email.trim(),
      'password': password,
      'returnSecureToken': true,
    });
    _user = AppUser(
      data['localId'] as String,
      data['email'] as String?,
      data['displayName'] as String?,
    );
    _events.add(_user);
  }

  Future<void> register(String name, String email, String password) async {
    final data = await _post('signUp', {
      'email': email.trim(),
      'password': password,
      'returnSecureToken': true,
    });
    try {
      await _post('update', {
        'idToken': data['idToken'],
        'displayName': name.trim(),
        'returnSecureToken': false,
      });
    } catch (_) {
      // Аккаунт уже создан: не предлагаем повторно регистрировать тот же email.
      throw const AuthFailure('PROFILE_UPDATE_FAILED');
    }
    _user = AppUser(data['localId'] as String, email.trim(), name.trim());
    _events.add(_user);
  }

  Future<void> reset(String email) async {
    await _post('sendOobCode', {
      'requestType': 'PASSWORD_RESET',
      'email': email.trim(),
    });
  }

  Future<void> signOut() async {
    _user = null;
    _events.add(null);
  }

  void dispose() {
    _client.close();
    _events.close();
  }

  static String message(Object error) {
    if (error is! AuthFailure) {
      return 'Не удалось выполнить действие. Попробуйте ещё раз.';
    }
    return switch (error.code) {
      'EMAIL_EXISTS' => 'Этот email уже зарегистрирован.',
      'INVALID_EMAIL' => 'Проверьте адрес электронной почты.',
      'WEAK_PASSWORD' || 'PASSWORD_DOES_NOT_MEET_REQUIREMENTS' =>
        'Пароль не соответствует политике Firebase.',
      'INVALID_LOGIN_CREDENTIALS' ||
      'INVALID_PASSWORD' ||
      'EMAIL_NOT_FOUND' => 'Неверный email или пароль.',
      'NETWORK' => 'Нет соединения с сервером. Проверьте интернет.',
      'TOO_MANY_ATTEMPTS_TRY_LATER' =>
        'Слишком много попыток. Попробуйте позже.',
      'OPERATION_NOT_ALLOWED' || 'PASSWORD_LOGIN_DISABLED' =>
        'В Firebase необходимо включить вход Email/Password.',
      'USER_DISABLED' => 'Учётная запись отключена.',
      'PROFILE_UPDATE_FAILED' =>
        'Аккаунт создан, но имя сохранить не удалось. Переключитесь на вход и войдите с вашим email и паролем.',
      _ => 'Ошибка Firebase (${error.code}). Проверьте настройки проекта.',
    };
  }
}
