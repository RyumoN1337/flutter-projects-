import 'package:flutter/material.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudyApp(firebaseReady: AuthService.configured));
}

class StudyApp extends StatelessWidget {
  final bool firebaseReady;
  const StudyApp({super.key, this.firebaseReady = false});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Dart Study',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4355B9)),
      scaffoldBackgroundColor: const Color(0xFFF6F7FC),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF6F7FC),
        centerTitle: false,
      ),
    ),
    home: SessionGate(firebaseReady: firebaseReady),
  );
}

class SessionGate extends StatefulWidget {
  final bool firebaseReady;
  const SessionGate({super.key, required this.firebaseReady});
  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  bool guest = false;
  late final AuthService? auth = widget.firebaseReady ? AuthService() : null;
  @override
  void dispose() {
    auth?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (guest) {
      return HomeScreen(
        userId: 'guest',
        displayName: 'Гость',
        guest: true,
        onSignOut: () async => setState(() => guest = false),
      );
    }
    final login = AuthScreen(
      auth: auth,
      onGuest: () => setState(() => guest = true),
    );
    if (auth == null) return login;
    return StreamBuilder(
      stream: auth!.changes,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) return login;
        return HomeScreen(
          key: ValueKey(user.uid),
          userId: user.uid,
          displayName: user.displayName ?? user.email ?? 'Студент',
          guest: false,
          onSignOut: auth!.signOut,
        );
      },
    );
  }
}
