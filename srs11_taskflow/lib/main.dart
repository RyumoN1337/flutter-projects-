import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/dependencies.dart';
import 'src/presentation/bloc/app_cubit.dart';
import 'src/presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(
    BlocProvider(
      create: (_) => getIt<AppCubit>(),
      child: Builder(
        builder: (context) => TaskFlowApp(state: context.read<AppCubit>()),
      ),
    ),
  );
}

class TaskFlowApp extends StatelessWidget {
  final AppCubit state;
  const TaskFlowApp({super.key, required this.state});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TaskFlow',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff5265db)),
      scaffoldBackgroundColor: const Color(0xfff5f6fb),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    home: HomeScreen(state: state),
  );
}
