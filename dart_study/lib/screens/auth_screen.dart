import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  final AuthService? auth;
  final VoidCallback onGuest;
  const AuthScreen({super.key, required this.auth, required this.onGuest});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), email = TextEditingController();
  final password = TextEditingController(), confirm = TextEditingController();
  bool register = false, busy = false, hidden = true;
  String? feedback;
  bool validEmail(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
  @override
  void dispose() {
    for (final c in [name, email, password, confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit({bool reset = false}) async {
    if (reset) {
      if (!validEmail(email.text)) {
        setState(() => feedback = 'Сначала введите корректный email.');
        return;
      }
    } else if (!form.currentState!.validate()) {
      return;
    }
    if (widget.auth == null) {
      setState(
        () => feedback =
            'Подключите Firebase по README.md. Сейчас доступен гостевой режим.',
      );
      return;
    }
    setState(() {
      busy = true;
      feedback = null;
    });
    try {
      if (reset) {
        await widget.auth!.reset(email.text);
        if (mounted) {
          setState(
            () => feedback =
                'Если аккаунт существует, инструкции отправлены на email.',
          );
        }
      } else if (register) {
        await widget.auth!.register(name.text, email.text, password.text);
      } else {
        await widget.auth!.signIn(email.text, password.text);
      }
    } catch (e) {
      if (mounted) setState(() => feedback = AuthService.message(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.school_rounded,
                    size: 64,
                    color: Color(0xFF4355B9),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Dart Study',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Учись. Практикуйся. Двигайся вперёд.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    register ? 'Создать аккаунт' : 'С возвращением',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  if (register) ...[
                    TextFormField(
                      controller: name,
                      enabled: !busy,
                      decoration: const InputDecoration(
                        labelText: 'Имя',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) => (v?.trim().length ?? 0) < 2
                          ? 'Введите имя (от 2 символов)'
                          : null,
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    controller: email,
                    enabled: !busy,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: (v) =>
                        validEmail(v ?? '') ? null : 'Введите корректный email',
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: password,
                    enabled: !busy,
                    obscureText: hidden,
                    decoration: InputDecoration(
                      labelText: 'Пароль',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: hidden ? 'Показать пароль' : 'Скрыть пароль',
                        onPressed: () => setState(() => hidden = !hidden),
                        icon: Icon(
                          hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (v) => (v?.length ?? 0) < (register ? 8 : 1)
                        ? (register ? 'Минимум 8 символов' : 'Введите пароль')
                        : null,
                  ),
                  if (register) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: confirm,
                      enabled: !busy,
                      obscureText: hidden,
                      decoration: const InputDecoration(
                        labelText: 'Повтор пароля',
                      ),
                      validator: (v) =>
                          v != password.text ? 'Пароли не совпадают' : null,
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (feedback != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(feedback!),
                    ),
                  FilledButton(
                    onPressed: busy ? null : () => submit(),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(register ? 'Зарегистрироваться' : 'Войти'),
                    ),
                  ),
                  if (!register)
                    TextButton(
                      onPressed: busy ? null : () => submit(reset: true),
                      child: const Text('Забыли пароль?'),
                    ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() {
                            register = !register;
                            feedback = null;
                            form.currentState?.reset();
                          }),
                    child: Text(
                      register
                          ? 'Уже есть аккаунт? Войти'
                          : 'Нет аккаунта? Регистрация',
                    ),
                  ),
                  const Divider(height: 24),
                  OutlinedButton.icon(
                    onPressed: busy ? null : widget.onGuest,
                    icon: const Icon(Icons.explore_outlined),
                    label: const Text('Посмотреть как гость'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.auth == null
                        ? 'Firebase не подключён. Гостевой режим работает без регистрации.'
                        : 'Вход через Firebase Authentication.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
