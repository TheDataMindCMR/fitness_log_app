import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/auth_provider.dart';
import 'views/auth_page.dart';
import 'views/main_navigation.dart';
import 'package:project_fitness_log/views/add_workout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: FitnessLog()));
}

class FitnessLog extends ConsumerStatefulWidget {
  const FitnessLog({super.key});

  @override
  ConsumerState<FitnessLog> createState() => _FitnessAppState();
}

class _FitnessAppState extends ConsumerState<FitnessLog> {
  ThemeMode _themeMode = ThemeMode.system;

  void toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider.notifier);
    final user = ref.watch(authProvider);

    return MaterialApp(
      title: 'Fitness Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _themeMode,
      home: user != null
          ? MainNavigation(
              onThemeChanged: toggleTheme,
              isDarkMode: _themeMode == ThemeMode.dark,
            )
          : const AuthPage(),
      routes: {
        '/add-workout': (context) => const AddWorkoutView(),
      },
    );
  }
}
