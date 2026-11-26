
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/services/auth_repository.dart';
import 'core/services/crash_reporting_service.dart';
import 'core/theme/app_theme.dart';

import 'firebase_options.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

// ==========================================
// ЗАПУСК ЗАСТОСУНКУ
// ==========================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ініціалізація Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Ініціалізація Firebase Crashlytics
  await CrashReportingService.instance.initialize();

  // Запуск застосунку
  runApp(const CreativeOrganizerApp());
}

// ==========================================
// ОСНОВНИЙ ЗАСТОСУНОК
// ==========================================

class CreativeOrganizerApp extends StatelessWidget {
  const CreativeOrganizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Creative Space — Органайзер творчих проєктів',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}

// ==========================================
// ПЕРЕВІРКА АВТОРИЗАЦІЇ
// ==========================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthRepository.instance.authStateChanges(),
      builder: (context, snapshot) {

        // Помилка перевірки авторизації
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text(
                'Не вдалося перевірити сеанс. '
                'Перезапустіть застосунок.',
              ),
            ),
          );
        }

        // Очікування відповіді Firebase
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Визначення початкового екрана
        if (snapshot.data == null) {
          return const LoginScreen();
        }

        return const HomeScreen();
      },
    );
  }
}
